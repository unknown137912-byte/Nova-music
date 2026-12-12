import SwiftUI

struct LibraryView: View {
    enum Tab: String, CaseIterable, Identifiable {
        case liked = "Liked Songs"
        case playlists = "Playlists"
        case history = "History"

        var id: Self { self }
    }

    @Environment(AppModel.self) private var appModel
    @State private var tab: Tab = .liked

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Your Library")
                            .font(.largeTitle.bold())
                            .foregroundStyle(Color.cadenceInk)
                        Text("The music you have made your own.")
                            .foregroundStyle(Color.cadenceMutedInk)
                    }
                    Spacer()
                    Button {
                        appModel.presentedSheet = .createPlaylist
                    } label: {
                        Label("New playlist", systemImage: "plus")
                    }
                    .buttonStyle(PrimaryActionButtonStyle())
                }

                Picker("Library section", selection: $tab) {
                    ForEach(Tab.allCases) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 450)

                switch tab {
                case .liked:
                    TrackCollectionView(
                        items: appModel.library.likedTracks,
                        emptySymbol: "heart",
                        emptyTitle: "Save songs you love",
                        emptyMessage: "Use the heart action on any track and it will appear here."
                    )
                case .playlists:
                    PlaylistCollectionView()
                case .history:
                    TrackCollectionView(
                        items: appModel.library.history,
                        emptySymbol: "clock.arrow.circlepath",
                        emptyTitle: "Your listening history is empty",
                        emptyMessage: "Music you play in Cadence will appear here."
                    )
                }
            }
            .frame(maxWidth: 980, alignment: .leading)
            .padding(.horizontal, 34)
            .padding(.top, 28)
            .padding(.bottom, 42)
        }
        .navigationTitle("Library")
    }
}

private struct TrackCollectionView: View {
    let items: [MediaItem]
    let emptySymbol: String
    let emptyTitle: String
    let emptyMessage: String

    var body: some View {
        if items.isEmpty {
            EmptyState(symbolName: emptySymbol, title: emptyTitle, message: emptyMessage)
                .padding(.top, 22)
        } else {
            SurfaceCard {
                VStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        TrackRow(item: item, index: index)
                        if item.id != items.last?.id {
                            Divider().overlay(.white.opacity(0.08))
                        }
                    }
                }
            }
        }
    }
}

private struct PlaylistCollectionView: View {
    @Environment(AppModel.self) private var appModel

    var body: some View {
        if appModel.library.playlists.isEmpty {
            EmptyState(
                symbolName: "music.note.list",
                title: "Make your first playlist",
                message: "Create a space for the songs you want to keep together.",
                actionTitle: "New playlist",
                action: { appModel.presentedSheet = .createPlaylist }
            )
            .padding(.top, 22)
        } else {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 16)], spacing: 16) {
                ForEach(appModel.library.playlists) { playlist in
                    NavigationLink(value: AppRoute.playlist(playlist.id)) {
                        SurfaceCard {
                            VStack(alignment: .leading, spacing: 14) {
                                Image(systemName: "music.note.list")
                                    .font(.title2)
                                    .foregroundStyle(Color.cadenceAccent)
                                    .frame(width: 48, height: 48)
                                    .background(Color.cadenceAccent.opacity(0.15), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                Text(playlist.name)
                                    .font(.headline)
                                    .foregroundStyle(Color.cadenceInk)
                                    .lineLimit(1)
                                Text("\(playlist.tracks.count) \(playlist.tracks.count == 1 ? "song" : "songs")")
                                    .font(.subheadline)
                                    .foregroundStyle(Color.cadenceMutedInk)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            appModel.library.deletePlaylist(id: playlist.id)
                        } label: {
                            Label("Delete playlist", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }
}

struct CreatePlaylistView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var appModel
    @State private var name = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("New Playlist")
                .font(.title2.bold())
                .foregroundStyle(Color.cadenceInk)
            TextField("Playlist name", text: $name)
                .textFieldStyle(.roundedBorder)
                .onSubmit(createPlaylist)
            HStack {
                Spacer()
                Button("Cancel", role: .cancel) {
                    dismiss()
                }
                Button("Create", action: createPlaylist)
                    .buttonStyle(PrimaryActionButtonStyle())
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(26)
        .frame(width: 390)
        .background(Color.cadenceCanvas)
    }

    private func createPlaylist() {
        guard let playlist = appModel.library.createPlaylist(named: name) else { return }
        appModel.showMessage("Created \(playlist.name)")
        dismiss()
    }
}

struct LocalPlaylistDetailView: View {
    @Environment(AppModel.self) private var appModel
    let playlistID: LocalPlaylist.ID

    private var playlist: LocalPlaylist? {
        appModel.library.playlists.first { $0.id == playlistID }
    }

    var body: some View {
        Group {
            if let playlist {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        HStack(alignment: .bottom, spacing: 18) {
                            Image(systemName: "music.note.list")
                                .font(.system(size: 38))
                                .foregroundStyle(Color.cadenceAccent)
                                .frame(width: 112, height: 112)
                                .background(Color.cadenceAccent.opacity(0.15), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                            VStack(alignment: .leading, spacing: 6) {
                                Text("PLAYLIST")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(Color.cadenceAccent)
                                Text(playlist.name)
                                    .font(.largeTitle.bold())
                                    .foregroundStyle(Color.cadenceInk)
                                Text("\(playlist.tracks.count) \(playlist.tracks.count == 1 ? "song" : "songs")")
                                    .foregroundStyle(Color.cadenceMutedInk)
                            }
                            Spacer()
                            Button {
                                if let first = playlist.tracks.first {
                                    appModel.play(first, queue: playlist.tracks)
                                }
                            } label: {
                                Label("Play", systemImage: "play.fill")
                            }
                            .buttonStyle(PrimaryActionButtonStyle())
                            .disabled(playlist.tracks.isEmpty)
                        }

                        if playlist.tracks.isEmpty {
                            EmptyState(symbolName: "music.note", title: "This playlist is waiting for music", message: "Use a track’s action menu to add it here.")
                        } else {
                            SurfaceCard {
                                VStack(spacing: 0) {
                                    ForEach(Array(playlist.tracks.enumerated()), id: \.element.id) { index, item in
                                        TrackRow(item: item, index: index)
                                        if item.id != playlist.tracks.last?.id {
                                            Divider().overlay(.white.opacity(0.08))
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxWidth: 980, alignment: .leading)
                    .padding(34)
                }
                .navigationTitle(playlist.name)
            } else {
                EmptyState(symbolName: "music.note.list", title: "Playlist not found", message: "It may have been deleted in another window.")
                    .navigationTitle("Playlist")
            }
        }
        .background(Color.cadenceCanvas)
    }
}
