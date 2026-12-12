import XCTest
@testable import Cadence

final class CadenceFoundationTests: XCTestCase {
    func testBundledCatalogSearchFindsTrackByArtist() async throws {
        let catalog = BundledCatalogService()

        let results = try await catalog.search(for: "Mira")

        XCTAssertEqual(results.tracks.map(\.title), ["Afterglow"])
        XCTAssertEqual(results.albums.map(\.title), ["Open Water"])
        XCTAssertEqual(results.artists.map(\.title), ["Mira Sol"])
    }

    func testEmptySearchDoesNotReturnEveryCatalogItem() async throws {
        let catalog = BundledCatalogService()

        let results = try await catalog.search(for: "   ")

        XCTAssertTrue(results.isEmpty)
    }

    @MainActor
    func testLibraryDoesNotAddDuplicateTrackToPlaylist() {
        let store = LibraryStore()
        let item = sampleTrack
        let playlist = store.createPlaylist(named: "Evening")

        XCTAssertNotNil(playlist)
        guard let playlist else { return }

        store.add(item, to: playlist.id)
        store.add(item, to: playlist.id)

        XCTAssertEqual(store.playlists.first?.tracks, [item])
    }

    @MainActor
    func testPlaybackQueueMovesToNextItem() {
        let first = sampleTrack
        let second = MediaItem(
            id: "second",
            kind: .track,
            title: "Second",
            subtitle: "Cadence",
            artist: "Cadence",
            durationSeconds: 180,
            artworkTone: .ocean
        )
        let player = PlaybackController()

        player.play(first, in: [first, second])
        player.skipNext()

        XCTAssertEqual(player.currentItem, second)
        XCTAssertEqual(player.currentIndex, 1)
        XCTAssertTrue(player.isPlaying)
    }

    private var sampleTrack: MediaItem {
        MediaItem(
            id: "sample",
            kind: .track,
            title: "Sample Track",
            subtitle: "Cadence",
            artist: "Cadence",
            durationSeconds: 200,
            artworkTone: .violet
        )
    }
}
