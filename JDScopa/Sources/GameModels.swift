import Foundation
import JavaScriptCore

struct PlayingCard: Decodable, Identifiable, Equatable {
    let id: String
    let suit: String
    let value: Int
    var name: String {
        let rank = [1: "Asso", 8: "Fante", 9: "Cavallo", 10: "Re"][value] ?? String(value)
        return "\(rank) di \(suit)"
    }
}

struct ScoreRow: Decodable, Identifiable {
    let key: String
    let values: [Int]
    let points: [Int]
    var id: String { key }
    var title: String {
        ["cards": "Carte", "denari": "Denari", "settebello": "Settebello",
         "primiera": "Primiera", "scopes": "Scope"][key] ?? key
    }
}

struct RoundResult: Decodable {
    let rows: [ScoreRow]
    let points: [Int]
}

struct LastMove: Decodable {
    let player: Int
    let card: PlayingCard
    let taken: [PlayingCard]
    let sweep: Bool
}

struct MatchState: Decodable {
    let round: Int
    let hands: [[PlayingCard]]
    let captured: [[PlayingCard]]
    let scopes: [Int]
    let table: [PlayingCard]
    let deck: [PlayingCard]
    let total: [Int]
    let target: Int
    let difficulty: String
    let stage: String
    let turn: Int
    let result: RoundResult?
    let lastMove: LastMove?
}

final class ScopaEngineBridge {
    private let context = JSContext()!
    private(set) var error: String?

    init() {
        context.exceptionHandler = { [weak self] _, exception in
            self?.error = exception?.toString() ?? "Errore del motore"
        }
        for name in ["engine", "bridge"] {
            guard let url = Bundle.main.url(forResource: name, withExtension: "js", subdirectory: "Engine"),
                  let source = try? String(contentsOf: url, encoding: .utf8) else {
                error = "Risorsa del motore non disponibile: \(name)"
                continue
            }
            context.evaluateScript(source)
        }
    }

    private func call(_ name: String, _ arguments: [Any]) -> String? {
        error = nil
        guard let function = context.objectForKeyedSubscript(name), !function.isUndefined,
              let value = function.call(withArguments: arguments), !value.isUndefined,
              !value.isNull, error == nil else { return nil }
        return value.toString()
    }

    func state(_ function: String, _ arguments: [Any] = []) -> (MatchState, String)? {
        guard let json = call(function, arguments), let data = json.data(using: .utf8),
              let state = try? JSONDecoder().decode(MatchState.self, from: data),
              state.hands.count == 2, state.captured.count == 2, state.total.count == 2,
              state.scopes.count == 2 else { return nil }
        return (state, json)
    }

    func legal(_ card: String) -> [[String]] {
        guard let json = call("legalFor", [card]), let data = json.data(using: .utf8) else { return [] }
        return (try? JSONDecoder().decode([[String]].self, from: data)) ?? []
    }

    func play(_ card: String, capture: [String]) -> (MatchState, String)? {
        guard let data = try? JSONEncoder().encode(capture),
              let json = String(data: data, encoding: .utf8) else { return nil }
        return state("humanMove", [card, json])
    }
}
