import Foundation
import Observation

@MainActor
@Observable
final class LibraryStore {
    private(set) var likedTracks: [MediaItem] = []
    private(set) var history: [MediaItem] = []
    private(set) var playlists: [LocalPlaylist] = []

    func isLiked(_ item: MediaItem) -> Bool {
        likedTracks.contains(item)
    }

    func toggleLike(_ item: MediaItem) {
        if let index = likedTracks.firstIndex(of: item) {
            likedTracks.remove(at: index)
        } else {
            likedTracks.insert(item, at: 0)
        }
    }

    func recordPlayed(_ item: MediaItem) {
        history.removeAll { $0.id == item.id }
        history.insert(item, at: 0)
    }

    @discardableResult
    func createPlaylist(named name: String) -> LocalPlaylist? {
        let cleanedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedName.isEmpty else { return nil }
        let playlist = LocalPlaylist(name: cleanedName)
        playlists.insert(playlist, at: 0)
        return playlist
    }

    func add(_ item: MediaItem, to playlistID: LocalPlaylist.ID) {
        guard let index = playlists.firstIndex(where: { $0.id == playlistID }) else { return }
        guard !playlists[index].tracks.contains(item) else { return }
        playlists[index].tracks.append(item)
    }

    func deletePlaylist(id: LocalPlaylist.ID) {
        playlists.removeAll { $0.id == id }
    }
}
