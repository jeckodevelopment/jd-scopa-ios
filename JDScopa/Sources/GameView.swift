import SwiftUI

struct GameView: View {
    @EnvironmentObject private var store: GameStore
    let onHome: () -> Void
    let onScore: () -> Void

    var body: some View {
        if let state = store.state {
            GeometryReader { geo in
                let compact = geo.size.height < 630
                VStack(spacing: compact ? 8 : 13) {
                    HStack {
                        Button(action: onHome) {
                            Image(systemName: "chevron.left").font(.headline)
                                .frame(width: 44, height: 44)
                        }.accessibilityLabel("Torna alla home")
                        Spacer()
                        Brand()
                        Spacer()
                        Button(action: onScore) {
                            Image(systemName: "chart.bar").font(.headline)
                                .frame(width: 44, height: 44)
                        }.accessibilityLabel("Punteggio e prese")
                    }
                    .foregroundStyle(JDStyle.ink)
                    VStack(spacing: 0) {
                        scoreboard(state)
                        Divider().overlay(JDStyle.pale.opacity(0.2)).padding(.vertical, 8)
                        opponent(state)
                        HStack {
                            Text(String(format: "SMAZZATA %02d", state.round))
                            Spacer()
                            Image(systemName: "square.stack").font(.caption)
                            Text("\(state.deck.count) NEL MAZZO")
                        }
                        .font(.system(size: 10, weight: .semibold)).tracking(1)
                        .foregroundStyle(JDStyle.pale.opacity(0.75))
                        .padding(.vertical, 10)
                        table(store.preview?.phase == .played ? (store.preview?.previousTable ?? state.table) : state.table, width: geo.size.width - 44, compact: compact)
                            .frame(maxHeight: .infinity)
                        Text(turnMessage(state))
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(JDStyle.pale)
                            .frame(maxWidth: .infinity, minHeight: 34)
                            .accessibilityAddTraits(.updatesFrequently)
                        hand(state, compact: compact)
                        if state.stage == "playing" {
                            PrimaryButton(title: "Conferma giocata", enabled: store.canConfirm) { store.confirm() }
                                .padding(.top, 8)
                        } else {
                            result(state)
                        }
                    }
                    .padding(14)
                    .background(JDStyle.felt, in: RoundedRectangle(cornerRadius: 22))
                    .overlay(RoundedRectangle(cornerRadius: 17).strokeBorder(JDStyle.pale.opacity(0.18)).padding(6).allowsHitTesting(false))
                    .overlay {
                        if let preview = store.preview {
                            ComputerMoveView(preview: preview)
                                .transition(.opacity)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
            }
            .task(id: "\(state.stage)-\(state.turn)-\(state.round)-\(state.hands[1].count)") {
                if state.stage == "playing" && state.turn == 1 {
                    try? await Task.sleep(nanoseconds: 650_000_000)
                    if !Task.isCancelled {
                        withAnimation(.easeInOut(duration: 0.25)) { store.computerTurn() }
                    }
                }
            }
        }
    }

    private func scoreboard(_ state: MatchState) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("LA PARTITA").font(.system(size: 10, weight: .semibold)).tracking(1.3)
                Text("Ai \(state.target) punti").font(.caption).opacity(0.7)
            }
            Spacer()
            Text("Tu").font(.subheadline)
            Text("\(state.total[0]) : \(state.total[1])")
                .font(.custom("Georgia", size: 25)).foregroundStyle(JDStyle.gold)
                .monospacedDigit()
            Text("Computer").font(.subheadline)
        }.foregroundStyle(JDStyle.pale)
    }

    private func opponent(_ state: MatchState) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "person.crop.circle").font(.title2)
            Text("Computer").font(.subheadline)
            Spacer()
            ForEach(0..<state.hands[1].count, id: \.self) { i in
                CardFace(id: "back").frame(width: 27)
                    .rotationEffect(.degrees(Double(i - 1) * 5))
            }
            Spacer()
            VStack(spacing: 2) {
                Text("\(state.captured[1].count)").font(.headline)
                Text("prese").font(.caption2)
            }
        }.foregroundStyle(JDStyle.pale)
    }

    private func table(_ cards: [PlayingCard], width: CGFloat, compact: Bool) -> some View {
        let count = max(3, min(5, Int(width / (compact ? 53 : 60))))
        let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: count)
        return ScrollView {
            if cards.isEmpty {
                VStack(spacing: 6) {
                    Text("JD").font(JDStyle.wordmark(38))
                    Text("UNA BELLA MANO").font(.system(size: 9, weight: .medium)).tracking(1.5)
                }
                .foregroundStyle(JDStyle.pale.opacity(0.32))
                .frame(maxWidth: .infinity, minHeight: 90)
            } else {
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(cards) { card in
                        Button {
                            withAnimation(.easeInOut(duration: 0.16)) { store.toggleTable(card) }
                        } label: {
                            let selected = store.tableSelection.contains(card.id)
                            CardFace(id: card.id)
                                .overlay {
                                    RoundedRectangle(cornerRadius: 5)
                                        .strokeBorder(selected ? JDStyle.gold : .clear, lineWidth: 3)
                                }
                                .shadow(color: selected ? JDStyle.gold.opacity(0.65) : .clear, radius: 5)
                                .offset(y: selected ? -7 : 0)
                                .zIndex(selected ? 1 : 0)
                        }
                        .accessibilityLabel(card.name)
                        .accessibilityAddTraits(store.tableSelection.contains(card.id) ? .isSelected : [])
                    }
                }.padding(.horizontal, 4).padding(.vertical, 11)
            }
        }
        .frame(minHeight: 76)
    }

    private func hand(_ state: MatchState, compact: Bool) -> some View {
        VStack(spacing: 5) {
            HStack {
                Text("LE TUE CARTE").font(.system(size: 10, weight: .semibold)).tracking(1.2)
                Spacer()
                Text("\(state.captured[0].count) prese · \(state.scopes[0]) scope").font(.caption)
            }.foregroundStyle(JDStyle.pale.opacity(0.8))
            HStack(spacing: 12) {
                ForEach(state.hands[0]) { card in
                    Button {
                        withAnimation(.easeInOut(duration: 0.16)) { store.select(card) }
                    } label: {
                        CardFace(id: card.id)
                            .overlay {
                                RoundedRectangle(cornerRadius: 5)
                                    .strokeBorder(store.selected == card.id ? JDStyle.gold : .clear, lineWidth: 3)
                            }
                            .offset(y: store.selected == card.id ? -4 : 0)
                    }
                    .accessibilityLabel(card.name)
                    .accessibilityAddTraits(store.selected == card.id ? .isSelected : [])
                    .disabled(store.preview != nil || state.turn != 0 || state.stage != "playing")
                }
            }
            .frame(height: compact ? 88 : 108)
            .frame(maxWidth: .infinity)
        }
    }

    private func turnMessage(_ state: MatchState) -> String {
        if state.stage != "playing" { return "Smazzata conclusa" }
        if state.turn == 1 { return "Il computer sta giocando…" }
        if store.selected == nil { return "Tocca una carta per giocare" }
        if store.options.isEmpty { return "La carta resterà sul tavolo" }
        return "Seleziona le carte da prendere"
    }

    @ViewBuilder private func result(_ state: MatchState) -> some View {
        if let result = state.result {
            VStack(spacing: 7) {
                Text("Punti della smazzata  \(result.points[0]) : \(result.points[1])")
                    .font(.subheadline).foregroundStyle(JDStyle.pale)
                if state.stage == "match-over" {
                    Text(state.total[0] > state.total[1] ? "Hai vinto!" : "Vince il computer")
                        .font(JDStyle.wordmark(23)).foregroundStyle(JDStyle.gold)
                    PrimaryButton(title: "Torna alla home", action: onHome)
                } else {
                    PrimaryButton(title: "Prossima smazzata") { store.nextRound() }
                }
            }
        }
    }
}

struct ScoreView: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            List {
                if let state = store.state {
                    Section("Partita") {
                        LabeledContent("Tu", value: String(state.total[0]))
                        LabeledContent("Computer", value: String(state.total[1]))
                        LabeledContent("Scope", value: "\(state.scopes[0]) / \(state.scopes[1])")
                    }
                    if let result = state.result {
                        Section("Punti della smazzata · Tu / Computer") {
                            ForEach(result.rows) { row in
                                LabeledContent(row.title, value: row.points.map(String.init).joined(separator: " / "))
                            }
                        }
                    }
                    Section("Le tue prese") {
                        ForEach(state.captured[0]) { card in
                            Text(card.name)
                        }
                    }
                }
            }
            .navigationTitle("Punteggio")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fine") { dismiss() } } }
        }
    }
}

private struct ComputerMoveView: View {
    let preview: ComputerPreview

    var body: some View {
        ZStack {
            Color.black.opacity(0.38)
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .contentShape(Rectangle())
                .onTapGesture {}
            VStack(spacing: 12) {
                Text(preview.phase == .played ? "Il computer gioca" : (preview.move.sweep ? "Scopa del computer!" : "Il computer prende"))
                    .font(.headline)
                    .foregroundStyle(JDStyle.ink)
                CardFace(id: preview.move.card.id)
                    .frame(width: 68, height: 106)
                Text(preview.move.card.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(JDStyle.ink)
                if preview.phase == .capture {
                    Image(systemName: "arrow.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(JDStyle.red)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(preview.move.taken) { card in
                                CardFace(id: card.id).frame(width: 42, height: 66)
                                    .accessibilityLabel(card.name)
                            }
                        }
                    }
                    .frame(maxWidth: 230, maxHeight: 70)
                }
            }
            .padding(18)
            .background(JDStyle.paper, in: RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.25), radius: 12)
            .padding(16)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.updatesFrequently)
    }
}
