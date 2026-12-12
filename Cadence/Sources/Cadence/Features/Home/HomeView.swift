import SwiftUI

struct HomeView: View {
    @Environment(AppModel.self) private var appModel

    private var firstPlayableItem: MediaItem? {
        appModel.homeSections
            .flatMap(\.items)
            .first(where: { $0.kind == .track })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 34) {
                HomeHeroView(featuredItem: firstPlayableItem)

                switch appModel.homePhase {
                case .idle, .loading:
                    LoadingState()
                case .failed(let message):
                    EmptyState(
                        symbolName: "wifi.exclamationmark",
                        title: "Home could not load",
                        message: message,
                        actionTitle: "Try again",
                        action: appModel.reloadHome
                    )
                case .empty:
                    EmptyState(
                        symbolName: "sparkles",
                        title: "Your home is ready for music",
                        message: "Recommendations will appear here once the catalog is connected.",
                        actionTitle: "Refresh",
                        action: appModel.reloadHome
                    )
                case .loaded:
                    ForEach(appModel.homeSections) { section in
                        HomeSectionView(section: section)
                    }
                }
            }
            .frame(maxWidth: CadenceTheme.contentMaxWidth, alignment: .leading)
            .padding(.horizontal, 34)
            .padding(.top, 28)
            .padding(.bottom, 42)
        }
        .navigationTitle("Home")
    }
}

private struct HomeHeroView: View {
    @Environment(AppModel.self) private var appModel
    let featuredItem: MediaItem?

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.indigo.opacity(0.92), .purple.opacity(0.66), .cadenceSurface],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(alignment: .topTrailing) {
                    Circle()
                        .fill(.white.opacity(0.10))
                        .frame(width: 260, height: 260)
                        .blur(radius: 2)
                        .offset(x: 72, y: -88)
                }

            HStack(alignment: .bottom, spacing: 28) {
                VStack(alignment: .leading, spacing: 14) {
                    ServiceStatusPill()

                    Text("Find your\nnext feeling.")
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.cadenceInk)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("A calmer, faster native space for the music that meets you where you are.")
                        .font(.body)
                        .foregroundStyle(.white.opacity(0.70))
                        .frame(maxWidth: 430, alignment: .leading)

                    HStack(spacing: 10) {
                        Button {
                            if let featuredItem {
                                appModel.play(featuredItem)
                            }
                        } label: {
                            Label("Play a fresh pick", systemImage: "play.fill")
                        }
                        .buttonStyle(PrimaryActionButtonStyle())
                        .disabled(featuredItem == nil)

                        Button {
                            appModel.selectedSection = .search
                        } label: {
                            Label("Explore", systemImage: "magnifyingglass")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color.cadenceInk)
                                .padding(.horizontal, 15)
                                .padding(.vertical, 10)
                                .background(.white.opacity(0.12), in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                Spacer(minLength: 0)

                if let featuredItem {
                    ArtworkView(item: featuredItem, size: 190, cornerRadius: 24)
                        .shadow(color: .black.opacity(0.24), radius: 22, y: 12)
                        .accessibilityHidden(true)
                }
            }
            .padding(30)
        }
        .frame(minHeight: 280)
    }
}

private struct HomeSectionView: View {
    @Environment(AppModel.self) private var appModel
    let section: MediaSection

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeading(title: section.title, subtitle: section.subtitle, actionTitle: "See all") {
                appModel.showMessage("Full collection view is next in the catalog integration slice")
            }

            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: 16) {
                    ForEach(section.items) { item in
                        MediaCard(
                            item: item,
                            onOpen: { appModel.showMedia(item) },
                            onPlay: { appModel.play(item, queue: section.items.filter { $0.kind == .track }) }
                        )
                    }
                }
                .padding(.horizontal, 1)
            }
            .scrollIndicators(.hidden)
        }
    }
}
