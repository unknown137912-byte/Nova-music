import SwiftUI

@main
struct CadenceApp: App {
    @State private var appModel = AppModel()

    var body: some Scene {
        WindowGroup {
            CadenceRootView()
                .environment(appModel)
                .preferredColorScheme(.dark)
        }
        .defaultSize(width: 1_280, height: 820)
        .commands {
            CommandMenu("Playback") {
                Button(appModel.playback.isPlaying ? "Pause" : "Play") {
                    appModel.playback.togglePlayback()
                }
                .keyboardShortcut(.space, modifiers: [])
                .disabled(appModel.playback.currentItem == nil)

                Button("Next") {
                    appModel.playback.skipNext()
                }
                .keyboardShortcut(.rightArrow, modifiers: [.command])
                .disabled(!appModel.playback.hasNext)

                Button("Previous") {
                    appModel.playback.skipPrevious()
                }
                .keyboardShortcut(.leftArrow, modifiers: [.command])
                .disabled(!appModel.playback.hasPrevious)
            }
        }
    }
}
