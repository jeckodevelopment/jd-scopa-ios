import SwiftUI
import UIKit
import AudioToolbox

@MainActor
final class GameStore: ObservableObject {
    @Published private(set) var state: MatchState?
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

    func start(difficulty: String, target: Int) {
        guard let update = engine.state("newMatch", [difficulty, target]) else { fail(); return }
        accept(update)
        feedback()
    }

    func select(_ card: PlayingCard) {
        guard state?.stage == "playing", state?.turn == 0 else { return }
        if selected == card.id { clearSelection(); return }
        selected = card.id
        options = engine.legal(card.id)
        tableSelection = options.count == 1 ? Set(options[0]) : []
        feedback()
    }

    func toggleTable(_ card: PlayingCard) {
        guard selected != nil, state?.turn == 0,
              options.contains(where: { $0.contains(card.id) }) else { return }
        if tableSelection.contains(card.id) { tableSelection.remove(card.id) }
        else { tableSelection.insert(card.id) }
        feedback()
    }

    func confirm() {
        guard canConfirm, let selected else { return }
        guard let update = engine.play(selected, capture: Array(tableSelection)) else { fail(); return }
        accept(update)
        feedback()
    }

    func computerTurn() {
        guard state?.stage == "playing", state?.turn == 1 else { return }
        guard let update = engine.state("computerMove") else { fail(); return }
        accept(update)
        feedback()
    }

    func nextRound() {
        guard let update = engine.state("advanceRound") else { fail(); return }
        accept(update)
    }
}
