import Foundation

enum AppSection: String, CaseIterable, Hashable, Identifiable {
    case home
    case search
    case library
    case downloads
    case settings

    var id: Self { self }

    var title: String {
        switch self {
        case .home: "Home"
        case .search: "Search"
        case .library: "Library"
        case .downloads: "Downloads"
        case .settings: "Settings"
        }
    }

    var symbolName: String {
        switch self {
        case .home: "house"
        case .search: "magnifyingglass"
        case .library: "rectangle.stack"
        case .downloads: "arrow.down.circle"
        case .settings: "gearshape"
        }
    }
}

enum AppRoute: Hashable {
    case media(MediaItem)
    case playlist(LocalPlaylist.ID)
}

enum AppSheet: Identifiable {
    case nowPlaying
    case queue
    case createPlaylist

    var id: String {
        switch self {
        case .nowPlaying: "now-playing"
        case .queue: "queue"
        case .createPlaylist: "create-playlist"
        }
    }
}
