import SwiftUI

@main
struct JDScopaApp: App {
    @StateObject private var store = GameStore()
    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(store)
        }
    }
}

enum JDStyle {
    static let paper = Color(red: 0.953, green: 0.941, blue: 0.906)
    static let ink = Color(red: 0.149, green: 0.239, blue: 0.208)
    static let red = Color(red: 0.671, green: 0.282, blue: 0.220)
    static let gold = Color(red: 0.85, green: 0.71, blue: 0.40)
    static let pale = Color(red: 0.90, green: 0.92, blue: 0.83)
    static let felt = LinearGradient(colors: [Color(red: 0.18, green: 0.40, blue: 0.31),
                                                Color(red: 0.12, green: 0.32, blue: 0.25),
                                                Color(red: 0.08, green: 0.23, blue: 0.19)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing)
    static func wordmark(_ size: CGFloat) -> Font { .custom("Georgia-Italic", size: size) }
}

struct Brand: View {
    var light = false
    var body: some View {
        HStack(spacing: 9) {
            Text("JD").font(.custom("Georgia", size: 15))
                .frame(width: 34, height: 34)
                .overlay(Circle().strokeBorder((light ? JDStyle.pale : JDStyle.ink).opacity(0.35)))
            (Text("scopa").foregroundColor(light ? JDStyle.pale : JDStyle.ink)
             + Text(".").foregroundColor(JDStyle.red))
                .font(JDStyle.wordmark(38))
        }
        .accessibilityLabel("JD Scopa")
    }
}

struct PrimaryButton: View {
    let title: String
    var enabled = true
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(.system(size: 17, weight: .semibold))
                .frame(maxWidth: .infinity, minHeight: 50)
                .foregroundStyle(JDStyle.ink)
                .background(JDStyle.gold, in: RoundedRectangle(cornerRadius: 16))
        }.disabled(!enabled).opacity(enabled ? 1 : 0.45)
    }
}

private final class CardImageCache {
    static let shared = CardImageCache()
    private let cache = NSCache<NSString, UIImage>()
    func image(_ id: String) -> UIImage? {
        if let image = cache.object(forKey: id as NSString) { return image }
        guard let url = Bundle.main.url(forResource: id, withExtension: "png", subdirectory: "Cards"),
              let image = UIImage(contentsOfFile: url.path) else { return nil }
        cache.setObject(image, forKey: id as NSString)
        return image
    }
}

struct CardFace: View {
    let id: String
    var body: some View {
        Group {
            if let image = CardImageCache.shared.image(id) {
                Image(uiImage: image).resizable().interpolation(.high).scaledToFit()
            } else {
                RoundedRectangle(cornerRadius: 5).fill(JDStyle.paper)
            }
        }
        .aspectRatio(100/156, contentMode: .fit)
        .shadow(color: .black.opacity(0.22), radius: 3, x: 0, y: 3)
        .accessibilityHidden(true)
    }
}

struct RootView: View {
    @EnvironmentObject private var store: GameStore
    @State private var screen: Screen = .home
    @State private var sheet: Sheet?
    @State private var didPrepareScreenshot = false
    enum Screen { case home, game }
    enum Sheet: String, Identifiable {
        case setup, settings, rules, score
        var id: String { rawValue }
    }

    var body: some View {
        ZStack {
            JDStyle.paper.ignoresSafeArea()
            if screen == .home {
                home
            } else {
                GameView(onHome: { screen = .home }, onScore: { sheet = .score })
            }
        }
        .onAppear { prepareScreenshotIfRequested() }
        .preferredColorScheme(.light)
        .sheet(item: $sheet) { item in
            switch item {
            case .setup:
                SetupView { difficulty, target in
                    if store.start(difficulty: difficulty, target: target) {
                        screen = .game
                        sheet = nil
                    }
                }
            case .settings: SettingsView()
            case .rules: RulesView()
            case .score: ScoreView()
            }
        }
        .alert("JD Scopa", isPresented: Binding(get: { store.errorMessage != nil },
                                                 set: { if !$0 { store.errorMessage = nil } })) {
            Button("OK", role: .cancel) { store.errorMessage = nil }
        } message: { Text(store.errorMessage ?? "") }
    }

    private func prepareScreenshotIfRequested() {
        #if DEBUG
        guard !didPrepareScreenshot else { return }
        didPrepareScreenshot = true
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-jd-screenshot-setup") {
            sheet = .setup
        } else if args.contains("-jd-screenshot-game") {
            // Debug-only presentation for simulator screenshots.
            for _ in 0..<20 {
                guard store.start(difficulty: "standard", target: 11) else { return }
                if store.state?.turn == 0 { break }
            }
            if let state = store.state, state.turn == 0 {
                for card in state.hands[0] {
                    store.select(card)
                    if !store.options.isEmpty { break }
                }
                screen = .game
            }
        }
        #endif
    }

    private var home: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 22) {
                    HStack {
                        Brand()
                        Spacer()
                        Button { sheet = .settings } label: {
                            Image(systemName: "gearshape").font(.title3)
                                .frame(width: 44, height: 44)
                                .background(.white.opacity(0.45), in: Circle())
                        }.accessibilityLabel("Impostazioni")
                    }
                    VStack(spacing: 18) {
                        Spacer(minLength: 12)
                        ZStack {
                            CardFace(id: "denari-7").rotationEffect(.degrees(-20)).offset(x: -57, y: 10)
                            CardFace(id: "coppe-1").rotationEffect(.degrees(-7)).offset(x: -20)
                            CardFace(id: "spade-10").rotationEffect(.degrees(8)).offset(x: 22)
                            CardFace(id: "bastoni-7").rotationEffect(.degrees(21)).offset(x: 59, y: 10)
                        }
                        .frame(width: 88, height: 140)
                        .padding(.vertical, 22)
                        .accessibilityHidden(true)
                        Text("Una bella mano").font(JDStyle.wordmark(36)).foregroundStyle(JDStyle.pale)
                        Text("QUARANTA CARTE. UNA BELLA PARTITA.")
                            .font(.system(size: 9, weight: .semibold)).tracking(1.7)
                            .foregroundStyle(JDStyle.pale.opacity(0.72))
                        Spacer(minLength: 12)
                    }
                    .frame(maxWidth: .infinity, minHeight: min(320, geo.size.height * 0.44))
                    .background(JDStyle.felt, in: RoundedRectangle(cornerRadius: 26))
                    .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(JDStyle.pale.opacity(0.18)).padding(8))
                    VStack(spacing: 12) {
                        if store.hasResumableMatch {
                            PrimaryButton(title: "Riprendi partita") { screen = .game }
                            Button("Nuova partita") { sheet = .setup }
                                .font(.headline).frame(maxWidth: .infinity, minHeight: 44)
                        } else {
                            PrimaryButton(title: store.state?.stage == "match-over" ? "Nuova partita" : "Gioca") { sheet = .setup }
                        }
                        Button("Come si gioca") { sheet = .rules }
                            .font(.subheadline.weight(.medium)).frame(minHeight: 44)
                    }
                    Text("SCOPA CLASSICA · 1 CONTRO 1").font(.system(size: 9, weight: .semibold))
                        .tracking(1.5).foregroundStyle(JDStyle.ink.opacity(0.55))
                }
                .foregroundStyle(JDStyle.ink)
                .padding(22)
                .frame(minHeight: geo.size.height, alignment: .center)
                .frame(maxWidth: 540)
                .frame(maxWidth: .infinity)
            }
        }
    }
}

struct SetupView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: GameStore
    @State private var difficulty = "standard"
    @State private var target = 11
    @State private var confirmReplace = false
    let start: (String, Int) -> Void
    var body: some View {
        NavigationStack {
            Form {
                Section("Difficoltà") {
                    ForEach(0..<3) { index in
                        let item = [("easy", "Rilassata"), ("standard", "Classica"), ("hard", "Esperta")][index]
                        Button {
                            difficulty = item.0
                        } label: {
                            HStack {
                                Text(item.1).foregroundStyle(JDStyle.ink)
                                Spacer()
                                if difficulty == item.0 { Image(systemName: "checkmark").foregroundStyle(JDStyle.red) }
                            }
                        }
                    }
                }
                Section("Punti della partita") {
                    Picker("Traguardo", selection: $target) {
                        ForEach([11, 16, 21], id: \.self) { Text("\($0)").tag($0) }
                    }.pickerStyle(.segmented)
                }
                Section {
                    PrimaryButton(title: "Inizia partita") {
                        if store.hasResumableMatch { confirmReplace = true }
                        else { start(difficulty, target) }
                    }.listRowInsets(EdgeInsets())
                }
            }
            .scrollContentBackground(.hidden).background(JDStyle.paper)
            .navigationTitle("Nuova partita")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Chiudi") { dismiss() } } }
            .confirmationDialog("Sostituire la partita salvata?", isPresented: $confirmReplace, titleVisibility: .visible) {
                Button("Inizia nuova partita", role: .destructive) { start(difficulty, target) }
                Button("Annulla", role: .cancel) {}
            }
        }
    }
}

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: GameStore
    var body: some View {
        NavigationStack {
            Form {
                Toggle("Suoni", isOn: $store.sound)
                Toggle("Feedback aptico", isOn: $store.haptics)
            }
            .navigationTitle("Impostazioni")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fine") { dismiss() } } }
        }
    }
}

struct RulesView: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            List {
                Section("La presa") {
                    Text("Scegli una carta dalla mano. Se sul tavolo c’è una carta dello stesso valore, devi prendere una di quelle carte.")
                    Text("In assenza di una carta uguale puoi prendere una combinazione di carte la cui somma corrisponde al valore giocato. Se non puoi prendere, la carta resta sul tavolo.")
                }
                Section("La scopa") {
                    Text("Quando svuoti il tavolo ottieni una scopa. L’ultima presa della smazzata non vale come scopa.")
                }
                Section("I punti") {
                    Text("A fine smazzata si assegnano i punti per carte, denari, settebello, primiera e scope. In caso di parità una categoria non assegna punti.")
                }
            }
            .navigationTitle("Come si gioca")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fine") { dismiss() } } }
        }
    }
}
