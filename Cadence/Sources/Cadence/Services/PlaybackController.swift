import Foundation
import Observation

/// Native UI playback state. The simulated ticker is a development stand-in
/// until the production Rust/libmpv bridge (or a verified Swift engine) is connected.
@MainActor
@Observable
final class PlaybackController {
    enum Status: Equatable {
        case idle
        case paused
        case playing
    }

    private(set) var status: Status = .idle
    private(set) var currentItem: MediaItem?
    private(set) var queue: [MediaItem] = []
    private(set) var currentIndex: Int?
    private(set) var elapsedSeconds: Double = 0

    var volume: Double = 0.8
    var repeatMode: PlaybackRepeatMode = .off
    var isShuffled = false

    var isPlaying: Bool { status == .playing }
    var hasPrevious: Bool { (currentIndex ?? 0) > 0 }
    var hasNext: Bool {
        guard let currentIndex else { return false }
        return currentIndex + 1 < queue.count || repeatMode == .all
    }

    var durationSeconds: Double {
        Double(currentItem?.durationSeconds ?? 0)
    }

    var progress: Double {
        guard durationSeconds > 0 else { return 0 }
        return min(max(elapsedSeconds / durationSeconds, 0), 1)
    }

    var elapsedText: String {
        Self.timeText(elapsedSeconds)
    }

    var durationText: String {
        Self.timeText(durationSeconds)
    }

    private var tickerTask: Task<Void, Never>?

    deinit {
        tickerTask?.cancel()
    }

    func queueForPlayback(from item: MediaItem, fallback: [MediaItem]) -> [MediaItem] {
        guard !fallback.isEmpty else { return [item] }
        guard fallback.contains(item) else { return [item] + fallback }
        return fallback
    }

    func play(_ item: MediaItem, in newQueue: [MediaItem]) {
        queue = newQueue.isEmpty ? [item] : newQueue
        currentIndex = queue.firstIndex(of: item) ?? 0
        currentItem = queue[currentIndex ?? 0]
        elapsedSeconds = 0
        status = .playing
        beginTickerIfNeeded()
    }

    func togglePlayback() {
        guard currentItem != nil else { return }
        status = isPlaying ? .paused : .playing
        if isPlaying {
            beginTickerIfNeeded()
        } else {
            tickerTask?.cancel()
            tickerTask = nil
        }
    }

    func seek(to progress: Double) {
        elapsedSeconds = durationSeconds * min(max(progress, 0), 1)
    }

    func skipNext() {
        guard !queue.isEmpty else { return }
        guard let currentIndex else {
            play(queue[0], in: queue)
            return
        }

        if currentIndex + 1 < queue.count {
            startItem(at: currentIndex + 1)
        } else if repeatMode == .all {
            startItem(at: 0)
        } else {
            status = .paused
            elapsedSeconds = durationSeconds
            tickerTask?.cancel()
            tickerTask = nil
        }
    }

    func skipPrevious() {
        guard let currentIndex else { return }
        if elapsedSeconds > 3 {
            elapsedSeconds = 0
        } else if currentIndex > 0 {
            startItem(at: currentIndex - 1)
        } else {
            elapsedSeconds = 0
        }
    }

    func enqueue(_ item: MediaItem) {
        guard !queue.contains(item) else { return }
        queue.append(item)
    }

    func removeFromQueue(at offsets: IndexSet) {
        let removedCurrentIndex = currentIndex.flatMap { index in offsets.contains(index) ? index : nil }
        queue.remove(atOffsets: offsets)

        if queue.isEmpty {
            reset()
        } else if removedCurrentIndex != nil {
            startItem(at: min(removedCurrentIndex ?? 0, queue.count - 1))
        } else if let currentIndex {
            self.currentIndex = currentIndex - offsets.filter { $0 < currentIndex }.count
        }
    }

    func moveQueueItems(from offsets: IndexSet, to destination: Int) {
        queue.move(fromOffsets: offsets, toOffset: destination)
        guard let currentItem else { return }
        currentIndex = queue.firstIndex(of: currentItem)
    }

    func clearQueue(keepingCurrentItem: Bool = true) {
        guard keepingCurrentItem, let currentItem else {
            reset()
            return
        }
        queue = [currentItem]
        currentIndex = 0
    }

    func cycleRepeatMode() {
        switch repeatMode {
        case .off: repeatMode = .all
        case .all: repeatMode = .one
        case .one: repeatMode = .off
        }
    }

    private func startItem(at index: Int) {
        guard queue.indices.contains(index) else { return }
        currentIndex = index
        currentItem = queue[index]
        elapsedSeconds = 0
        status = .playing
        beginTickerIfNeeded()
    }

    private func reset() {
        tickerTask?.cancel()
        tickerTask = nil
        status = .idle
        currentItem = nil
        queue = []
        currentIndex = nil
        elapsedSeconds = 0
    }

    private func beginTickerIfNeeded() {
        guard tickerTask == nil else { return }
        tickerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard !Task.isCancelled else { return }
                self?.advanceOneSecond()
            }
        }
    }

    private func advanceOneSecond() {
        guard isPlaying, durationSeconds > 0 else { return }
        elapsedSeconds += 1

        guard elapsedSeconds >= durationSeconds else { return }
        if repeatMode == .one {
            elapsedSeconds = 0
        } else {
            skipNext()
        }
    }

    private static func timeText(_ time: Double) -> String {
        let wholeSeconds = max(0, Int(time.rounded(.down)))
        return String(format: "%d:%02d", wholeSeconds / 60, wholeSeconds % 60)
    }
}
