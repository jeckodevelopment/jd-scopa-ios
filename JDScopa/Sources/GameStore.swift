import SwiftUI
import UIKit
import AudioToolbox

struct ComputerPreview: Identifiable {
    enum Phase { case played, capture }
    let id = UUID()
    let move: LastMove
    let previousTable: [PlayingCard]
    var phase: Phase = .played
}

@MainActor
final class GameStore: ObservableObject {
    @Published private(set) var state: MatchState?
    @Published private(set) var preview: ComputerPreview?
    @Published private(set) var selected: String?
    @Published private(set) var tableSelection: Set<String> = []
    @Published private(set) var options: [[String]] = []
    @Published var errorMessage: String?
    @Published var sound: Bool { didSet { defaults.set(sound, forKey: "sound") } }
    @Published var haptics: Bool { didSet { defaults.set(haptics, forKey: "haptics") } }
    private let defaults: UserDefaults
    private let engine = ScopaEngineBridge()
    private let saveKey = "jd-scopa.match.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        sound = defaults.object(forKey: "sound") as? Bool ?? true
        haptics = defaults.object(forKey: "haptics") as? Bool ?? true
        if let saved = defaults.string(forKey: saveKey) {
            if let restored = engine.state("restoreMatch", [saved]) { accept(restored) }
            else { defaults.removeObject(forKey: saveKey) }
        }
    }

    var hasResumableMatch: Bool {
        guard let state else { return false }
        return state.stage == "playing" || state.stage == "round-over"
    }

    var canConfirm: Bool {
        guard selected != nil else { return false }
        if options.isEmpty { return true }
        return options.contains { Set($0) == tableSelection }
    }

    private func accept(_ update: (MatchState, String)) {
        state = update.0
        defaults.set(update.1, forKey: saveKey)
        clearSelection()
    }

    private func clearSelection() {
        selected = nil
        tableSelection = []
        options = []
    }

    private func feedback() {
        if haptics { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
        if sound { AudioServicesPlaySystemSound(1104) }
    }

    private func fail() {
        errorMessage = engine.error ?? "Impossibile aggiornare la partita."
    }

    @discardableResult
    func start(difficulty: String, target: Int) -> Bool {
        guard let update = engine.state("newMatch", [difficulty, target]) else { fail(); return false }
        preview = nil
        accept(update)
        feedback()
        return true
    }

    func select(_ card: PlayingCard) {
        guard preview == nil, state?.stage == "playing", state?.turn == 0 else { return }
        if selected == card.id { clearSelection(); return }
        selected = card.id
        options = engine.legal(card.id)
        tableSelection = options.count == 1 ? Set(options[0]) : []
        feedback()
    }

    func toggleTable(_ card: PlayingCard) {
        guard preview == nil, selected != nil, state?.turn == 0,
              options.contains(where: { $0.contains(card.id) }) else { return }
        if tableSelection.contains(card.id) { tableSelection.remove(card.id) }
        else { tableSelection.insert(card.id) }
        feedback()
    }

    func confirm() {
        guard preview == nil, canConfirm, let selected else { return }
        guard let update = engine.play(selected, capture: Array(tableSelection)) else { fail(); return }
        accept(update)
        feedback()
    }

    func computerTurn() {
        guard preview == nil, let previous = state, previous.stage == "playing", previous.turn == 1 else { return }
        guard let update = engine.state("computerMove"), let move = update.0.lastMove else { fail(); return }
        let presentation = ComputerPreview(move: move, previousTable: previous.table)
        preview = presentation
        // Save the completed move immediately so interruption cannot replay it.
        accept(update)
        feedback()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 550_000_000)
            guard preview?.id == presentation.id else { return }
            if !move.taken.isEmpty {
                withAnimation(.easeInOut(duration: 0.18)) { preview?.phase = .capture }
                try? await Task.sleep(nanoseconds: 500_000_000)
            }
            guard preview?.id == presentation.id else { return }
            withAnimation(.easeInOut(duration: 0.15)) { preview = nil }
        }
    }

    func nextRound() {
        guard preview == nil else { return }
        guard let update = engine.state("advanceRound") else { fail(); return }
        accept(update)
    }
}
