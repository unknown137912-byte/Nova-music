import SwiftUI

struct CadenceRootView: View {
    @Environment(AppModel.self) private var appModel

    var body: some View {
        @Bindable var appModel = appModel

        ZStack(alignment: .bottom) {
            Color.cadenceCanvas
                .ignoresSafeArea()

            NavigationSplitView {
                SidebarView(selection: $appModel.selectedSection)
            } detail: {
                NavigationStack(path: $appModel.navigationPath) {
                    AppContentView()
                        .navigationDestination(for: AppRoute.self) { route in
                            switch route {
                            case .media(let item):
                                MediaDetailView(item: item)
                            case .playlist(let playlistID):
                                LocalPlaylistDetailView(playlistID: playlistID)
                            }
                        }
                }
            }
            .navigationSplitViewStyle(.balanced)
            .tint(Color.cadenceAccent)

            if let message = appModel.transientMessage {
                ToastBanner(message: message)
                    .padding(.bottom, appModel.playback.currentItem == nil ? 24 : 98)
                    .animation(.easeInOut(duration: 0.22), value: message)
                    .zIndex(2)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            MiniPlayerView()
        }
        .sheet(item: $appModel.presentedSheet) { sheet in
            switch sheet {
            case .nowPlaying:
                NowPlayingView()
            case .queue:
                QueueView()
            case .createPlaylist:
                CreatePlaylistView()
            }
        }
        .task {
            appModel.loadHomeIfNeeded()
        }
    }
}

private struct SidebarView: View {
    @Binding var selection: AppSection?

    var body: some View {
        List(selection: $selection) {
            Section {
                ForEach([AppSection.home, .search]) { section in
                    sidebarRow(for: section)
                }
            }

            Section("Your music") {
                ForEach([AppSection.library, .downloads]) { section in
                    sidebarRow(for: section)
                }
            }

            Section {
                sidebarRow(for: .settings)
            }
        }
        .listStyle(.sidebar)
        .scrollContentBackground(.hidden)
        .background(Color.cadenceCanvas)
        .navigationTitle("Cadence")
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button {
                    selection = .search
                } label: {
                    Image(systemName: "magnifyingglass")
                }
                .accessibilityLabel("Search music")
            }
        }
    }

    @ViewBuilder
    private func sidebarRow(for section: AppSection) -> some View {
        Label(section.title, systemImage: section.symbolName)
            .tag(Optional(section))
            .accessibilityIdentifier("sidebar-\(section.rawValue)")
    }
}

private struct AppContentView: View {
    @Environment(AppModel.self) private var appModel

    var body: some View {
        Group {
            switch appModel.selectedSection ?? .home {
            case .home:
                HomeView()
            case .search:
                SearchView()
            case .library:
                LibraryView()
            case .downloads:
                DownloadsView()
            case .settings:
                SettingsView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.cadenceCanvas)
    }
}
