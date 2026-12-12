import SwiftUI

struct MediaDetailView: View {
    @Environment(AppModel.self) private var appModel
    let item: MediaItem

    private var relatedTracks: [MediaItem] {
        appModel.homeSections
            .flatMap(\.items)
            .filter { $0.kind == .track && $0.id != item.id }
            .prefix(5)
            .map { $0 }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                HStack(alignment: .bottom, spacing: 24) {
                    ArtworkView(item: item, size: 196, cornerRadius: 26)
                        .shadow(color: .black.opacity(0.24), radius: 22, y: 12)

                    VStack(alignment: .leading, spacing: 9) {
                        Text(item.kind.displayName.uppercased())
                            .font(.caption.weight(.bold))
                            .tracking(1)
                            .foregroundStyle(Color.cadenceAccent)
                        Text(item.title)
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.cadenceInk)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(item.subtitle)
                            .font(.title3)
                            .foregroundStyle(Color.cadenceMutedInk)
                        if let durationText = item.durationText {
                            Text(durationText)
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(Color.cadenceMutedInk)
                        }

                        HStack(spacing: 10) {
                            Button {
                                appModel.play(item, queue: item.kind == .track ? [item] + relatedTracks : relatedTracks)
                            } label: {
                                Label("Play", systemImage: "play.fill")
                            }
                            .buttonStyle(PrimaryActionButtonStyle())

                            Button {
                                appModel.toggleLike(item)
                            } label: {
                                Image(systemName: appModel.library.isLiked(item) ? "heart.fill" : "heart")
                                    .foregroundStyle(appModel.library.isLiked(item) ? Color.cadenceAccentWarm : Color.cadenceInk)
                                    .frame(width: 38, height: 38)
                                    .background(.white.opacity(0.09), in: Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(appModel.library.isLiked(item) ? "Remove from Liked Songs" : "Save to Liked Songs")

                            Menu {
                                Button {
                                    appModel.addToQueue(item)
                                } label: {
                                    Label("Add to queue", systemImage: "text.line.first.and.arrowtriangle.forward")
                                }
                                if !appModel.library.playlists.isEmpty {
                                    Menu("Add to playlist") {
                                        ForEach(appModel.library.playlists) { playlist in
                                            Button(playlist.name) {
                                                appModel.addToPlaylist(item, playlistID: playlist.id)
                                            }
                                        }
                                    }
                                }
                            } label: {
                                Image(systemName: "ellipsis")
                                    .foregroundStyle(Color.cadenceInk)
                                    .frame(width: 38, height: 38)
                                    .background(.white.opacity(0.09), in: Circle())
                            }
                            .menuStyle(.borderlessButton)
                        }
                    }
                    Spacer(minLength: 0)
                }

                if item.kind == .track {
                    SurfaceCard {
                        HStack(spacing: 12) {
                            Image(systemName: "text.quote")
                                .foregroundStyle(Color.cadenceAccent)
                            Text("Synchronized lyrics and source-aware lyric recovery will be connected to this detail surface during the lyrics migration slice.")
                                .font(.subheadline)
                                .foregroundStyle(Color.cadenceMutedInk)
                            Spacer()
                        }
                    }
                }

                if !relatedTracks.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeading(title: "Continue listening", subtitle: "More from the native catalog fixture")
                        SurfaceCard {
                            VStack(spacing: 0) {
                                ForEach(Array(relatedTracks.enumerated()), id: \.element.id) { index, track in
                                    TrackRow(item: track, index: index)
                                    if track.id != relatedTracks.last?.id {
                                        Divider().overlay(.white.opacity(0.08))
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: 980, alignment: .leading)
            .padding(34)
        }
        .navigationTitle(item.title)
        .background(Color.cadenceCanvas)
    }
}
