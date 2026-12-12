import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var appModel
    @AppStorage("cadence.showDevelopmentServiceStatus") private var showDevelopmentServiceStatus = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Settings")
                        .font(.largeTitle.bold())
                        .foregroundStyle(Color.cadenceInk)
                    Text("Clear controls, no hidden placeholder preferences.")
                        .foregroundStyle(Color.cadenceMutedInk)
                }

                SurfaceCard {
                    VStack(alignment: .leading, spacing: 18) {
                        Label("Playback", systemImage: "speaker.wave.2")
                            .font(.headline)
                            .foregroundStyle(Color.cadenceInk)
                        HStack {
                            Text("Default volume")
                                .foregroundStyle(Color.cadenceInk)
                            Spacer()
                            Slider(value: Binding(
                                get: { appModel.playback.volume },
                                set: { appModel.playback.volume = $0 }
                            ), in: 0...1)
                            .frame(width: 180)
                            Text("\(Int(appModel.playback.volume * 100))%")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(Color.cadenceMutedInk)
                                .frame(width: 36, alignment: .trailing)
                        }
                        Divider().overlay(.white.opacity(0.08))
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Repeat mode")
                                    .foregroundStyle(Color.cadenceInk)
                                Text(appModel.playback.repeatMode.accessibilityLabel)
                                    .font(.caption)
                                    .foregroundStyle(Color.cadenceMutedInk)
                            }
                            Spacer()
                            Button("Change") {
                                appModel.playback.cycleRepeatMode()
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }

                SurfaceCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Label("Catalog & playback services", systemImage: "waveform.path.ecg")
                            .font(.headline)
                            .foregroundStyle(Color.cadenceInk)
                        Text("This foundation uses a deterministic development catalog and simulated player state so the native interface can be reviewed without claiming live music access. The production catalog, stream resolver, audio engine, downloads, OAuth, Keychain and SQLite adapters are separate migration slices.")
                            .font(.subheadline)
                            .foregroundStyle(Color.cadenceMutedInk)
                            .fixedSize(horizontal: false, vertical: true)
                        Toggle("Show development service status in Home", isOn: $showDevelopmentServiceStatus)
                            .tint(Color.cadenceAccent)
                    }
                }

                SurfaceCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Privacy", systemImage: "lock.shield")
                            .font(.headline)
                            .foregroundStyle(Color.cadenceInk)
                        Text("Cadence’s production migration will store session credentials in Keychain rather than plaintext local settings. No account credential is collected or stored by this foundation build.")
                            .font(.subheadline)
                            .foregroundStyle(Color.cadenceMutedInk)
                    }
                }
            }
            .frame(maxWidth: 820, alignment: .leading)
            .padding(.horizontal, 34)
            .padding(.top, 28)
            .padding(.bottom, 42)
        }
        .navigationTitle("Settings")
    }
}
