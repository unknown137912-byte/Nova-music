import Foundation
import Observation

@MainActor
enum ContentPhase: Equatable {
    case idle
    case loading
    case loaded
    case empty
    case failed(String)
}

@MainActor
@Observable
final class AppModel {
    var selectedSection: AppSection? = .home
    var navigationPath = [AppRoute]()
    var presentedSheet: AppSheet?

    var homeSections: [MediaSection] = []
    var homePhase: ContentPhase = .idle

    var searchQuery = ""
    var searchResults = CatalogSearchResults.empty
    var searchPhase: ContentPhase = .idle

    var transientMessage: String?

    let library = LibraryStore()
    let playback = PlaybackController()

    private let catalog: any CatalogProviding
    private var homeTask: Task<Void, Never>?
    private var searchTask: Task<Void, Never>?
    private var messageTask: Task<Void, Never>?

    init(catalog: any CatalogProviding = BundledCatalogService()) {
        self.catalog = catalog
    }

    deinit {
        homeTask?.cancel()
        searchTask?.cancel()
        messageTask?.cancel()
    }

    func loadHomeIfNeeded() {
        guard homePhase == .idle else { return }
        reloadHome()
    }

    func reloadHome() {
        homeTask?.cancel()
        homePhase = .loading

        homeTask = Task { [weak self, catalog] in
            do {
                let sections = try await catalog.homeSections()
                guard !Task.isCancelled else { return }
                self?.homeSections = sections
                self?.homePhase = sections.isEmpty ? .empty : .loaded
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }
                self?.homePhase = .failed(error.localizedDescription)
            }
        }
    }

    func updateSearch(for query: String) {
        searchTask?.cancel()
        let cleanedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanedQuery.isEmpty else {
            searchResults = .empty
            searchPhase = .idle
            return
        }

        searchPhase = .loading
        searchTask = Task { [weak self, catalog] in
            do {
                try await Task.sleep(nanoseconds: 250_000_000)
                try Task.checkCancellation()
                let results = try await catalog.search(for: cleanedQuery)
                guard !Task.isCancelled else { return }
                self?.searchResults = results
                self?.searchPhase = results.isEmpty ? .empty : .loaded
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }
                self?.searchPhase = .failed(error.localizedDescription)
            }
        }
    }

    func showMedia(_ item: MediaItem) {
        navigationPath.append(.media(item))
    }

    func play(_ item: MediaItem, queue: [MediaItem]? = nil) {
        let playbackQueue = queue ?? playback.queueForPlayback(from: item, fallback: allKnownTracks)
        playback.play(item, in: playbackQueue)
        library.recordPlayed(item)
    }

    func toggleLike(_ item: MediaItem) {
        library.toggleLike(item)
        let message = library.isLiked(item) ? "Saved to Liked Songs" : "Removed from Liked Songs"
        showMessage(message)
    }

    func addToQueue(_ item: MediaItem) {
        playback.enqueue(item)
        showMessage("Added to queue")
    }

    func addToPlaylist(_ item: MediaItem, playlistID: LocalPlaylist.ID) {
        library.add(item, to: playlistID)
        showMessage("Added to playlist")
    }

    func showMessage(_ message: String) {
        messageTask?.cancel()
        transientMessage = message
        messageTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_400_000_000)
            guard !Task.isCancelled else { return }
            self?.transientMessage = nil
        }
    }

    private var allKnownTracks: [MediaItem] {
        homeSections
            .flatMap(\.items)
            .filter { $0.kind == .track }
    }
}
