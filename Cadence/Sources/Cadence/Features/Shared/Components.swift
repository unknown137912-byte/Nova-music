import SwiftUI

struct ArtworkView: View {
    let item: MediaItem
    var size: CGFloat
    var cornerRadius: CGFloat = CadenceTheme.compactCornerRadius
    var showSymbol = true

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(LinearGradient(colors: item.artworkTone.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay {
                if showSymbol {
                    Image(systemName: item.kind.symbolName)
                        .font(.system(size: size * 0.30, weight: .medium))
                        .foregroundStyle(.white.opacity(0.86))
                        .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
                }
            }
            .overlay(alignment: .topTrailing) {
                if item.isExplicit {
                    Text("E")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white.opacity(0.9))
                        .padding(5)
                        .background(.black.opacity(0.28), in: Capsule())
                        .padding(7)
                        .accessibilityLabel("Explicit")
                }
            }
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

struct MediaCard: View {
    let item: MediaItem
    let onOpen: () -> Void
    let onPlay: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: 10) {
                    ArtworkView(item: item, size: 168, cornerRadius: CadenceTheme.cornerRadius)

                    Text(item.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.cadenceInk)
                        .lineLimit(1)

                    Text(item.subtitle)
                        .font(.caption)
                        .foregroundStyle(Color.cadenceMutedInk)
                        .lineLimit(1)
                }
                .frame(width: 168, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.accessibilityLabel)

            Button(action: onPlay) {
                Image(systemName: "play.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.cadenceCanvas)
                    .frame(width: 38, height: 38)
                    .background(.white, in: Circle())
                    .shadow(color: .black.opacity(0.25), radius: 10, y: 4)
            }
            .buttonStyle(.plain)
            .padding(10)
            .accessibilityLabel("Play \(item.title)")
        }
    }
}

struct TrackRow: View {
    @Environment(AppModel.self) private var appModel

    let item: MediaItem
    var index: Int?
    var showsArtwork = true
    var compact = false

    private var isCurrentItem: Bool {
        appModel.playback.currentItem?.id == item.id
    }

    var body: some View {
        HStack(spacing: 12) {
            if let index {
                Text("\(index + 1)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(isCurrentItem ? Color.cadenceAccent : Color.cadenceMutedInk)
                    .frame(width: 20, alignment: .trailing)
            }

            if showsArtwork {
                ArtworkView(item: item, size: compact ? 38 : 48, cornerRadius: 10)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(compact ? .subheadline : .body)
                    .fontWeight(isCurrentItem ? .semibold : .regular)
                    .foregroundStyle(isCurrentItem ? Color.cadenceAccent : Color.cadenceInk)
                    .lineLimit(1)
                Text(item.subtitle)
                    .font(.caption)
                    .foregroundStyle(Color.cadenceMutedInk)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            if item.isExplicit {
                Text("E")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color.cadenceMutedInk)
                    .accessibilityLabel("Explicit")
            }

            if let durationText = item.durationText {
                Text(durationText)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(Color.cadenceMutedInk)
            }

            Menu {
                Button {
                    appModel.play(item)
                } label: {
                    Label("Play now", systemImage: "play.fill")
                }

                Button {
                    appModel.addToQueue(item)
                } label: {
                    Label("Add to queue", systemImage: "text.line.first.and.arrowtriangle.forward")
                }

                Button {
                    appModel.toggleLike(item)
                } label: {
                    Label(appModel.library.isLiked(item) ? "Remove from Liked Songs" : "Save to Liked Songs", systemImage: appModel.library.isLiked(item) ? "heart.slash" : "heart")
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
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.cadenceMutedInk)
                    .frame(width: 28, height: 28)
                    .contentShape(Rectangle())
            }
            .menuStyle(.borderlessButton)
            .accessibilityLabel("Actions for \(item.title)")
        }
        .padding(.vertical, compact ? 5 : 8)
        .contentShape(Rectangle())
        .onTapGesture {
            appModel.play(item)
        }
        .accessibilityElement(children: .contain)
    }
}

struct SectionHeading: View {
    let title: String
    let subtitle: String?
    var actionTitle: String? = nil
    var action: (() -> Void)?

    var body: some View {
        HStack(alignment: .lastTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.cadenceInk)
                if let subtitle {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(Color.cadenceMutedInk)
                }
            }
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.cadenceAccent)
                    .buttonStyle(.plain)
            }
        }
    }
}

struct EmptyState: View {
    let symbolName: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: symbolName)
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(Color.cadenceMutedInk)
            Text(title)
                .font(.headline)
                .foregroundStyle(Color.cadenceInk)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Color.cadenceMutedInk)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 360)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(PrimaryActionButtonStyle())
            }
        }
        .padding(36)
        .frame(maxWidth: .infinity)
    }
}

struct LoadingState: View {
    var body: some View {
        HStack(spacing: 10) {
            ProgressView()
                .controlSize(.small)
            Text("Loading music…")
                .font(.subheadline)
                .foregroundStyle(Color.cadenceMutedInk)
        }
        .padding(28)
        .frame(maxWidth: .infinity)
    }
}

struct ServiceStatusPill: View {
    @AppStorage("cadence.showDevelopmentServiceStatus") private var showDevelopmentServiceStatus = true

    var body: some View {
        if showDevelopmentServiceStatus {
            Label("Native foundation · catalog service pending", systemImage: "hammer")
                .font(.caption.weight(.medium))
                .foregroundStyle(Color.cadenceMutedInk)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.white.opacity(0.07), in: Capsule())
                .accessibilityLabel("Native foundation. Production catalog service is pending integration.")
        }
    }
}

struct ToastBanner: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(Color.cadenceInk)
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay {
                Capsule().strokeBorder(.white.opacity(0.12), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.28), radius: 16, y: 8)
            .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
