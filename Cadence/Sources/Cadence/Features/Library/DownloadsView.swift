import SwiftUI

struct DownloadsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Downloads")
                        .font(.largeTitle.bold())
                        .foregroundStyle(Color.cadenceInk)
                    Text("Keep your listening ready when your connection is not.")
                        .foregroundStyle(Color.cadenceMutedInk)
                }

                SurfaceCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Label("Download engine migration", systemImage: "arrow.down.circle")
                            .font(.headline)
                            .foregroundStyle(Color.cadenceInk)
                        Text("The native download queue is intentionally not simulated. This view will become active only after stream resolution, file lifecycle, conversion and disk-space error handling are connected and tested.")
                            .font(.subheadline)
                            .foregroundStyle(Color.cadenceMutedInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                EmptyState(
                    symbolName: "arrow.down.to.line.compact",
                    title: "No downloads yet",
                    message: "There are no verified native download jobs to show."
                )
                .padding(.top, 22)
            }
            .frame(maxWidth: 820, alignment: .leading)
            .padding(.horizontal, 34)
            .padding(.top, 28)
            .padding(.bottom, 42)
        }
        .navigationTitle("Downloads")
    }
}
