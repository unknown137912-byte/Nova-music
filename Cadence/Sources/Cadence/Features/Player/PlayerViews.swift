import SwiftUI

struct MiniPlayerView: View {
    @Environment(AppModel.self) private var appModel

    var body: some View {
        if let item = appModel.playback.currentItem {
            HStack(spacing: 14) {
                Button {
                    appModel.presentedSheet = .nowPlaying
                } label: {
                    HStack(spacing: 11) {
                        ArtworkView(item: item, size: 46, cornerRadius: 12)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color.cadenceInk)
                                .lineLimit(1)
                            Text(item.artist)
                                .font(.caption)
                                .foregroundStyle(Color.cadenceMutedInk)
                                .lineLimit(1)
                        }
                    }
                    .frame(minWidth: 205, maxWidth: 330, alignment: .leading)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open Now Playing for \(item.title)")

                Spacer(minLength: 8)

                HStack(spacing: 8) {
                    Button {
                        appModel.playback.skipPrevious()
                    } label: {
                        Image(systemName: "backward.fill")
                    }
                    .buttonStyle(CircularControlStyle())
                    .disabled(!appModel.playback.hasPrevious && appModel.playback.elapsedSeconds <= 3)
                    .accessibilityLabel("Previous track")

                    Button {
                        appModel.playback.togglePlayback()
                    } label: {
                        Image(systemName: appModel.playback.isPlaying ? "pause.fill" : "play.fill")
                    }
                    .buttonStyle(CircularControlStyle(prominent: true))
                    .accessibilityLabel(appModel.playback.isPlaying ? "Pause" : "Play")

                    Button {
                        appModel.playback.skipNext()
                    } label: {
                        Image(systemName: "forward.fill")
                    }
                    .buttonStyle(CircularControlStyle())
                    .disabled(!appModel.playback.hasNext)
                    .accessibilityLabel("Next track")
                }

                Spacer(minLength: 8)

                HStack(spacing: 8) {
                    Image(systemName: "speaker.fill")
                        .font(.caption)
                        .foregroundStyle(Color.cadenceMutedInk)
                    Slider(value: Binding(
                        get: { appModel.playback.volume },
                        set: { appModel.playback.volume = $0 }
                    ), in: 0...1)
                    .frame(width: 100)
                    .accessibilityLabel("Volume")
                }

                Button {
                    appModel.presentedSheet = .queue
                } label: {
                    Label("Queue", systemImage: "text.line.first.and.arrowtriangle.forward")
                        .labelStyle(.iconOnly)
                        .foregroundStyle(Color.cadenceInk)
                        .frame(width: 36, height: 36)
                        .background(.white.opacity(0.09), in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open queue")
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 11)
            .background(.ultraThinMaterial)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(.white.opacity(0.10))
                    .frame(height: 1)
            }
        }
    }
}

struct NowPlayingView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var appModel

    private var item: MediaItem? { appModel.playback.currentItem }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: item?.artworkTone.colors.map { $0.opacity(0.38) } ?? [.cadenceCanvas, .cadenceSurface],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            Color.cadenceCanvas.opacity(0.62).ignoresSafeArea()

            if let item {
                ScrollView {
                    VStack(spacing: 28) {
                        HStack {
                            Text("NOW PLAYING")
                                .font(.caption.weight(.bold))
                                .tracking(1.2)
                                .foregroundStyle(Color.cadenceMutedInk)
                            Spacer()
                            Button {
                                dismiss()
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.headline)
                                    .frame(width: 34, height: 34)
                                    .background(.white.opacity(0.10), in: Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Close Now Playing")
                        }

                        ArtworkView(item: item, size: 360, cornerRadius: 28)
                            .shadow(color: .black.opacity(0.30), radius: 30, y: 18)

                        VStack(alignment: .leading, spacing: 5) {
                            Text(item.title)
                                .font(.title.bold())
                                .foregroundStyle(Color.cadenceInk)
                                .lineLimit(2)
                            Text(item.subtitle)
                                .font(.title3)
                                .foregroundStyle(Color.cadenceMutedInk)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: 580, alignment: .leading)

                        VStack(spacing: 8) {
                            Slider(value: Binding(
                                get: { appModel.playback.progress },
                                set: { appModel.playback.seek(to: $0) }
                            ), in: 0...1)
                            .tint(Color.cadenceInk)
                            .accessibilityLabel("Playback position")

                            HStack {
                                Text(appModel.playback.elapsedText)
                                Spacer()
                                Text(appModel.playback.durationText)
                            }
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(Color.cadenceMutedInk)
                        }
                        .frame(maxWidth: 580)

                        HStack(spacing: 20) {
                            Button {
                                appModel.playback.isShuffled.toggle()
                            } label: {
                                Image(systemName: "shuffle")
                            }
                            .buttonStyle(CircularControlStyle())
                            .tint(appModel.playback.isShuffled ? Color.cadenceAccent : Color.cadenceInk)
                            .accessibilityLabel("Shuffle")

                            Button {
                                appModel.playback.skipPrevious()
                            } label: {
                                Image(systemName: "backward.fill")
                            }
                            .buttonStyle(CircularControlStyle())
                            .disabled(!appModel.playback.hasPrevious && appModel.playback.elapsedSeconds <= 3)
                            .accessibilityLabel("Previous track")

                            Button {
                                appModel.playback.togglePlayback()
                            } label: {
                                Image(systemName: appModel.playback.isPlaying ? "pause.fill" : "play.fill")
                            }
                            .buttonStyle(CircularControlStyle(prominent: true))
                            .accessibilityLabel(appModel.playback.isPlaying ? "Pause" : "Play")

                            Button {
                                appModel.playback.skipNext()
                            } label: {
                                Image(systemName: "forward.fill")
                            }
                            .buttonStyle(CircularControlStyle())
                            .disabled(!appModel.playback.hasNext)
                            .accessibilityLabel("Next track")

                            Button {
                                appModel.playback.cycleRepeatMode()
                            } label: {
                                Image(systemName: appModel.playback.repeatMode.symbolName)
                            }
                            .buttonStyle(CircularControlStyle())
                            .tint(appModel.playback.repeatMode == .off ? Color.cadenceInk : Color.cadenceAccent)
                            .accessibilityLabel(appModel.playback.repeatMode.accessibilityLabel)
                        }

                        SurfaceCard {
                            HStack(spacing: 12) {
                                Image(systemName: "info.circle")
                                    .foregroundStyle(Color.cadenceAccent)
                                Text("Playback controls are native. Live stream and audio-engine wiring are the next service migration slice.")
                                    .font(.subheadline)
                                    .foregroundStyle(Color.cadenceMutedInk)
                                Spacer()
                            }
                        }
                        .frame(maxWidth: 580)
                    }
                    .frame(maxWidth: 680)
                    .padding(30)
                }
            } else {
                EmptyState(symbolName: "music.note", title: "Nothing is playing", message: "Choose a track from Home or Search to begin.")
            }
        }
        .frame(minWidth: 640, minHeight: 740)
    }
}

struct QueueView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var appModel

    var body: some View {
        NavigationStack {
            Group {
                if appModel.playback.queue.isEmpty {
                    EmptyState(symbolName: "text.line.first.and.arrowtriangle.forward", title: "Your queue is empty", message: "Add a track from any menu or play something from Home.")
                } else {
                    List {
                        ForEach(Array(appModel.playback.queue.enumerated()), id: \.offset) { index, item in
                            TrackRow(item: item, index: index, compact: true)
                        }
                        .onDelete(perform: appModel.playback.removeFromQueue)
                        .onMove(perform: appModel.playback.moveQueueItems)
                    }
                    .listStyle(.inset)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Color.cadenceCanvas)
            .navigationTitle("Queue")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItemGroup(placement: .automatic) {
                    if !appModel.playback.queue.isEmpty {
                        EditButton()
                        Button("Clear") {
                            appModel.playback.clearQueue()
                        }
                    }
                }
            }
        }
        .frame(minWidth: 520, minHeight: 520)
    }
}
