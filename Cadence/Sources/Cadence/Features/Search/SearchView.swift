import SwiftUI

struct SearchView: View {
    @Environment(AppModel.self) private var appModel

    var body: some View {
        @Bindable var appModel = appModel

        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Search")
                        .font(.largeTitle.bold())
                        .foregroundStyle(Color.cadenceInk)
                    Text("Search tracks, albums, artists and playlists.")
                        .foregroundStyle(Color.cadenceMutedInk)

                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(Color.cadenceMutedInk)
                        TextField("Try an artist, track or mood", text: $appModel.searchQuery)
                            .textFieldStyle(.plain)
                            .font(.title3)
                            .onChange(of: appModel.searchQuery) { _, newValue in
                                appModel.updateSearch(for: newValue)
                            }
                        if !appModel.searchQuery.isEmpty {
                            Button {
                                appModel.searchQuery = ""
                                appModel.updateSearch(for: "")
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(Color.cadenceMutedInk)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Clear search")
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(Color.cadenceSurface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(.white.opacity(0.08), lineWidth: 1)
                    }
                }

                searchContent
            }
            .frame(maxWidth: 920, alignment: .leading)
            .padding(.horizontal, 34)
            .padding(.top, 28)
            .padding(.bottom, 42)
        }
        .navigationTitle("Search")
    }

    @ViewBuilder
    private var searchContent: some View {
        switch appModel.searchPhase {
        case .idle:
            SearchSuggestionView()
        case .loading:
            LoadingState()
        case .failed(let message):
            EmptyState(
                symbolName: "magnifyingglass",
                title: "Search is unavailable",
                message: message,
                actionTitle: "Try again",
                action: { appModel.updateSearch(for: appModel.searchQuery) }
            )
        case .empty:
            EmptyState(
                symbolName: "music.note.list",
                title: "No matches for \(appModel.searchResults.query)",
                message: "Try a different spelling, artist, album or playlist.",
                actionTitle: "Clear search",
                action: {
                    appModel.searchQuery = ""
                    appModel.updateSearch(for: "")
                }
            )
        case .loaded:
            SearchResultsView(results: appModel.searchResults)
        }
    }
}

private struct SearchSuggestionView: View {
    @Environment(AppModel.self) private var appModel
    private let suggestions = ["Late Light", "Aster Vale", "Open Water", "Focus"]

    var body: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 14) {
                Label("Explore in a few words", systemImage: "sparkles")
                    .font(.headline)
                    .foregroundStyle(Color.cadenceInk)
                Text("Search is debounced and cancellable so only the result you asked for is allowed to update the screen.")
                    .font(.subheadline)
                    .foregroundStyle(Color.cadenceMutedInk)
                HStack(spacing: 8) {
                    ForEach(suggestions, id: \.self) { suggestion in
                        Button(suggestion) {
                            appModel.searchQuery = suggestion
                            appModel.updateSearch(for: suggestion)
                        }
                        .buttonStyle(.bordered)
                        .tint(Color.cadenceAccent)
                    }
                }
            }
        }
    }
}

private struct SearchResultsView: View {
    let results: CatalogSearchResults

    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            SearchGroup(title: "Tracks", items: results.tracks)
            SearchGroup(title: "Albums", items: results.albums)
            SearchGroup(title: "Artists", items: results.artists)
            SearchGroup(title: "Playlists", items: results.playlists)
        }
    }
}

private struct SearchGroup: View {
    @Environment(AppModel.self) private var appModel
    let title: String
    let items: [MediaItem]

    var body: some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                SectionHeading(title: title, subtitle: nil)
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
}
