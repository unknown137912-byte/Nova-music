import Foundation

protocol CatalogProviding: Sendable {
    func homeSections() async throws -> [MediaSection]
    func search(for query: String) async throws -> CatalogSearchResults
}

enum CatalogServiceError: LocalizedError, Equatable, Sendable {
    case unavailable
    case malformedResponse

    var errorDescription: String? {
        switch self {
        case .unavailable:
            "The music catalog is unavailable. Please try again."
        case .malformedResponse:
            "The music catalog returned incomplete data."
        }
    }
}

/// Development-only catalog data. It exercises every native layout without
/// misrepresenting this package as a live music-service integration.
actor BundledCatalogService: CatalogProviding {
    private let sections: [MediaSection]

    init() {
        let tracks = [
            MediaItem(id: "night-drive", kind: .track, title: "Night Drive", subtitle: "Aster Vale · Signal Bloom", artist: "Aster Vale", durationSeconds: 221, artworkTone: .midnight),
            MediaItem(id: "afterglow", kind: .track, title: "Afterglow", subtitle: "Mira Sol · Open Water", artist: "Mira Sol", durationSeconds: 198, artworkTone: .rose),
            MediaItem(id: "paper-suns", kind: .track, title: "Paper Suns", subtitle: "North Archive · Field Notes", artist: "North Archive", durationSeconds: 245, artworkTone: .gold),
            MediaItem(id: "parallel", kind: .track, title: "Parallel", subtitle: "The Low Current · Vectors", artist: "The Low Current", durationSeconds: 212, artworkTone: .ocean),
            MediaItem(id: "verdant", kind: .track, title: "Verdant", subtitle: "Lumen Park · Soft Focus", artist: "Lumen Park", durationSeconds: 239, artworkTone: .moss),
            MediaItem(id: "violet-hour", kind: .track, title: "Violet Hour", subtitle: "Sora Fields · Outer Rooms", artist: "Sora Fields", durationSeconds: 207, artworkTone: .violet)
        ]

        let albums = [
            MediaItem(id: "signal-bloom", kind: .album, title: "Signal Bloom", subtitle: "Aster Vale · 2026", artist: "Aster Vale", artworkTone: .midnight),
            MediaItem(id: "open-water", kind: .album, title: "Open Water", subtitle: "Mira Sol · 2026", artist: "Mira Sol", artworkTone: .ocean),
            MediaItem(id: "field-notes", kind: .album, title: "Field Notes", subtitle: "North Archive · 2025", artist: "North Archive", artworkTone: .gold),
            MediaItem(id: "outer-rooms", kind: .album, title: "Outer Rooms", subtitle: "Sora Fields · 2026", artist: "Sora Fields", artworkTone: .violet)
        ]

        let artists = [
            MediaItem(id: "aster-vale", kind: .artist, title: "Aster Vale", subtitle: "Artist · Dream pop", artist: "Aster Vale", artworkTone: .ember),
            MediaItem(id: "mira-sol", kind: .artist, title: "Mira Sol", subtitle: "Artist · Electronic", artist: "Mira Sol", artworkTone: .rose),
            MediaItem(id: "lumen-park", kind: .artist, title: "Lumen Park", subtitle: "Artist · Ambient", artist: "Lumen Park", artworkTone: .moss),
            MediaItem(id: "low-current", kind: .artist, title: "The Low Current", subtitle: "Artist · Indie", artist: "The Low Current", artworkTone: .cloud)
        ]

        let playlists = [
            MediaItem(id: "late-light", kind: .playlist, title: "Late Light", subtitle: "For unhurried evenings", artist: "Cadence", artworkTone: .ember),
            MediaItem(id: "clear-head", kind: .playlist, title: "Clear Head", subtitle: "Focus without the noise", artist: "Cadence", artworkTone: .cloud),
            MediaItem(id: "soft-edges", kind: .playlist, title: "Soft Edges", subtitle: "Warm electronic discoveries", artist: "Cadence", artworkTone: .violet),
            MediaItem(id: "first-light", kind: .playlist, title: "First Light", subtitle: "Gentle momentum for the morning", artist: "Cadence", artworkTone: .gold)
        ]

        sections = [
            MediaSection(id: "made-for-you", title: "Made for your moment", subtitle: "A fresh, calm place to begin", items: tracks),
            MediaSection(id: "albums", title: "Albums in focus", subtitle: "New full-length worlds", items: albums),
            MediaSection(id: "mixes", title: "Curated in Cadence", subtitle: "Listen without deciding", items: playlists),
            MediaSection(id: "artists", title: "Artists to follow", subtitle: "Keep close to the source", items: artists)
        ]
    }

    func homeSections() async throws -> [MediaSection] {
        try Task.checkCancellation()
        return sections
    }

    func search(for query: String) async throws -> CatalogSearchResults {
        try Task.checkCancellation()
        let normalizedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !normalizedQuery.isEmpty else { return .empty }

        let allItems = sections.flatMap(\.items)
        let matching = allItems.filter { item in
            [item.title, item.subtitle, item.artist, item.kind.displayName]
                .joined(separator: " ")
                .lowercased()
                .contains(normalizedQuery)
        }

        return CatalogSearchResults(
            query: query,
            tracks: matching.filter { $0.kind == .track },
            albums: matching.filter { $0.kind == .album },
            artists: matching.filter { $0.kind == .artist },
            playlists: matching.filter { $0.kind == .playlist }
        )
    }
}
