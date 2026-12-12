import Foundation

enum MediaKind: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case track
    case album
    case artist
    case playlist
    case station

    var id: Self { self }

    var displayName: String {
        rawValue.capitalized
    }

    var symbolName: String {
        switch self {
        case .track: "music.note"
        case .album: "square.stack"
        case .artist: "music.mic"
        case .playlist: "text.line.first.and.arrowtriangle.forward"
        case .station: "dot.radiowaves.left.and.right"
        }
    }
}

enum ArtworkTone: String, CaseIterable, Codable, Hashable, Sendable {
    case ember
    case violet
    case ocean
    case moss
    case rose
    case gold
    case midnight
    case cloud
}

struct MediaItem: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let kind: MediaKind
    let title: String
    let subtitle: String
    let artist: String
    let durationSeconds: Int?
    let artworkTone: ArtworkTone
    let isExplicit: Bool

    init(
        id: String,
        kind: MediaKind,
        title: String,
        subtitle: String,
        artist: String,
        durationSeconds: Int? = nil,
        artworkTone: ArtworkTone,
        isExplicit: Bool = false
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.subtitle = subtitle
        self.artist = artist
        self.durationSeconds = durationSeconds
        self.artworkTone = artworkTone
        self.isExplicit = isExplicit
    }

    var durationText: String? {
        guard let durationSeconds else { return nil }
        let minutes = durationSeconds / 60
        let seconds = durationSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var accessibilityLabel: String {
        var parts = [kind.displayName, title, subtitle]
        if let durationText { parts.append(durationText) }
        if isExplicit { parts.append("Explicit") }
        return parts.joined(separator: ", ")
    }
}

struct MediaSection: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let title: String
    let subtitle: String?
    let items: [MediaItem]
}

struct CatalogSearchResults: Hashable, Sendable {
    let query: String
    let tracks: [MediaItem]
    let albums: [MediaItem]
    let artists: [MediaItem]
    let playlists: [MediaItem]

    static let empty = CatalogSearchResults(
        query: "",
        tracks: [],
        albums: [],
        artists: [],
        playlists: []
    )

    var isEmpty: Bool {
        tracks.isEmpty && albums.isEmpty && artists.isEmpty && playlists.isEmpty
    }

    var allItems: [MediaItem] {
        tracks + albums + artists + playlists
    }
}

struct LocalPlaylist: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var name: String
    var tracks: [MediaItem]
    let createdAt: Date

    init(id: UUID = UUID(), name: String, tracks: [MediaItem] = [], createdAt: Date = .now) {
        self.id = id
        self.name = name
        self.tracks = tracks
        self.createdAt = createdAt
    }
}

enum PlaybackRepeatMode: String, CaseIterable, Hashable, Sendable {
    case off
    case all
    case one

    var symbolName: String {
        switch self {
        case .off, .all: "repeat"
        case .one: "repeat.1"
        }
    }

    var accessibilityLabel: String {
        switch self {
        case .off: "Repeat off"
        case .all: "Repeat all"
        case .one: "Repeat one"
        }
    }
}
