import SwiftUI

struct ContentView: View {
    @State private var playerLives: [Int] = [20, 20]
    @State private var startingLife: Int = 20
    @State private var playerLifeColors: [Color] = [.white, .white]
    @State private var selectedColorPlayerIndex: Int = 0

    @State private var showGameTools = false
    @State private var showLifeEditor = false
    @State private var showPlayerSelector = false
    @State private var showColorSelector = false
    @State private var showChampionMode = false

    @State private var newStartingLife = "20"
    @State private var toolResultTitle = "Dice Roll"
    @State private var toolResultValue = "20"
    @State private var rollHistory: [String] = []

    @State private var selectedChampion: Champion = Champion.sampleChampions[0]
    @State private var championDice: [ChampionDie] = Champion.sampleChampions[0].makeDice()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                ZStack {
                    switch playerLives.count {
                    case 2:
                        TwoPlayerLayout(
                            playerLives: $playerLives,
                            lifeColors: playerLifeColors
                        )
                    case 3:
                        ThreePlayerLayout(
                            playerLives: $playerLives,
                            lifeColors: playerLifeColors
                        )
                    case 4:
                        FourPlayerLayout(
                            playerLives: $playerLives,
                            lifeColors: playerLifeColors
                        )
                    default:
                        TwoPlayerLayout(
                            playerLives: $playerLives,
                            lifeColors: playerLifeColors
                        )
                    }
                }

                ControlBar(
                    onReset: resetGame,
                    onShowTools: {
                        showGameTools = true
                    },
                    onShowPlayers: {
                        showPlayerSelector = true
                    },
                    onShowLifeEditor: {
                        newStartingLife = "\(startingLife)"
                        showLifeEditor = true
                    },
                    onShowColors: {
                        showColorSelector = true
                    },
                    onShowChampionMode: {
                        showChampionMode = true
                    }
                )
            }

            if showGameTools {
                PopupCard {
                    VStack(spacing: 16) {
                        Text("Game Tools")
                            .font(.title3.bold())
                            .foregroundColor(.white)

                        Text(toolResultTitle)
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.85))

                        Text(toolResultValue)
                            .font(.system(size: 52, weight: .bold))
                            .foregroundColor(.white)

                        VStack(spacing: 10) {
                            HStack(spacing: 10) {
                                DiceButton(label: "d4") { rollDie(4) }
                                DiceButton(label: "d6") { rollDie(6) }
                                DiceButton(label: "d8") { rollDie(8) }
                            }

                            HStack(spacing: 10) {
                                DiceButton(label: "d10") { rollDie(10) }
                                DiceButton(label: "d12") { rollDie(12) }
                                DiceButton(label: "d20") { rollDie(20) }
                            }

                            Button {
                                flipCoin()
                            } label: {
                                Text("Flip Coin")
                                    .font(.headline)
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color.yellow)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Roll History")
                                .font(.headline)
                                .foregroundColor(.white)

                            ScrollView {
                                VStack(alignment: .leading, spacing: 6) {
                                    if rollHistory.isEmpty {
                                        Text("No rolls yet")
                                            .foregroundColor(.white.opacity(0.6))
                                    } else {
                                        ForEach(Array(rollHistory.enumerated()), id: \.offset) { _, item in
                                            Text(item)
                                                .foregroundColor(.white.opacity(0.9))
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                    }
                                }
                            }
                            .frame(maxHeight: 120)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        Button("Close") {
                            showGameTools = false
                        }
                        .padding(.top, 4)
                        .foregroundColor(.white.opacity(0.85))
                    }
                }
            }

            if showLifeEditor {
                PopupCard {
                    VStack(spacing: 16) {
                        Text("Set Starting Life")
                            .font(.title3.bold())
                            .foregroundColor(.white)

                        TextField("Enter life total", text: $newStartingLife)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                            .padding(.horizontal)

                        HStack(spacing: 12) {
                            Button("Cancel") {
                                showLifeEditor = false
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.white.opacity(0.12))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                            Button("Apply") {
                                applyStartingLife()
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.yellow)
                            .foregroundColor(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(.horizontal)
                    }
                }
            }

            if showPlayerSelector {
                PopupCard {
                    VStack(spacing: 16) {
                        Text("Choose Player Layout")
                            .font(.title3.bold())
                            .foregroundColor(.white)

                        ForEach(availablePlayerCounts(), id: \.self) { count in
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    playerLives = Array(repeating: startingLife, count: count)

                                    if playerLifeColors.count < count {
                                        while playerLifeColors.count < count {
                                            playerLifeColors.append(.white)
                                        }
                                    } else if playerLifeColors.count > count {
                                        playerLifeColors = Array(playerLifeColors.prefix(count))
                                    }

                                    clampSelectedColorIndex()
                                }
                                showPlayerSelector = false
                            } label: {
                                VStack(spacing: 8) {
                                    Text("\(count) Players")
                                        .font(.headline)
                                        .foregroundColor(.white)

                                    layoutPreview(for: count)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                        }

                        Button("Close") {
                            showPlayerSelector = false
                        }
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.top, 4)
                    }
                }
            }

            if showColorSelector {
                PopupCard {
                    VStack(spacing: 16) {
                        Text("Choose Player Color")
                            .font(.title3.bold())
                            .foregroundColor(.white)

                        HStack(spacing: 10) {
                            ForEach(0..<playerLives.count, id: \.self) { index in
                                Button {
                                    selectedColorPlayerIndex = index
                                } label: {
                                    Text("P\(index + 1)")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .frame(width: 44, height: 44)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(selectedColorPlayerIndex == index ? Color.yellow.opacity(0.35) : Color.white.opacity(0.08))
                                        )
                                }
                            }
                        }

                        HStack(spacing: 14) {
                            LifeColorChoice(
                                color: .white,
                                isSelected: playerLifeColors[selectedColorPlayerIndex] == .white
                            ) {
                                playerLifeColors[selectedColorPlayerIndex] = .white
                            }

                            LifeColorChoice(
                                color: .yellow,
                                isSelected: playerLifeColors[selectedColorPlayerIndex] == .yellow
                            ) {
                                playerLifeColors[selectedColorPlayerIndex] = .yellow
                            }

                            LifeColorChoice(
                                color: .red,
                                isSelected: playerLifeColors[selectedColorPlayerIndex] == .red
                            ) {
                                playerLifeColors[selectedColorPlayerIndex] = .red
                            }

                            LifeColorChoice(
                                color: .cyan,
                                isSelected: playerLifeColors[selectedColorPlayerIndex] == .cyan
                            ) {
                                playerLifeColors[selectedColorPlayerIndex] = .cyan
                            }
                        }

                        Button("Close") {
                            showColorSelector = false
                        }
                        .foregroundColor(.white.opacity(0.85))
                    }
                }
            }

            if showChampionMode {
                PopupCard {
                    VStack(spacing: 16) {
                        Text("Champion Dice Mode")
                            .font(.title3.bold())
                            .foregroundColor(.white)

                        Picker("Champion", selection: $selectedChampion) {
                            ForEach(Champion.sampleChampions) { champion in
                                Text(champion.name).tag(champion)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.white)
                        .onChange(of: selectedChampion) { _, newChampion in
                            championDice = newChampion.makeDice()
                        }

                        Button {
                            rollAllChampionDice()
                        } label: {
                            Text("Roll All 5 Dice")
                                .font(.headline)
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.yellow)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Tap: Active/Spent   •   Long Press: Reroll   •   Double Tap: Upgrade")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.75))
                        }

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                            ForEach($championDice) { $die in
                                ChampionDieView(die: $die) {
                                    let result = die.roll()
                                    addToHistory("Champion \(selectedChampion.name): rerolled d\(die.sides) → \(result)")
                                } onUpgrade: {
                                    let oldSides = die.sides
                                    die.upgrade()
                                    addToHistory("Champion \(selectedChampion.name): upgraded d\(oldSides) → d\(die.sides)")
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Champion Dice History")
                                .font(.headline)
                                .foregroundColor(.white)

                            ScrollView {
                                VStack(alignment: .leading, spacing: 6) {
                                    let filtered = rollHistory.filter { $0.contains("Champion") }
                                    if filtered.isEmpty {
                                        Text("No champion actions yet")
                                            .foregroundColor(.white.opacity(0.6))
                                    } else {
                                        ForEach(Array(filtered.prefix(8).enumerated()), id: \.offset) { _, item in
                                            Text(item)
                                                .foregroundColor(.white.opacity(0.9))
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                    }
                                }
                            }
                            .frame(maxHeight: 110)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        Button("Close") {
                            showChampionMode = false
                        }
                        .foregroundColor(.white.opacity(0.85))
                    }
                }
            }
        }
    }

    private func availablePlayerCounts() -> [Int] {
        switch playerLives.count {
        case 2: return [3, 4]
        case 3: return [2, 4]
        case 4: return [2, 3]
        default: return [2]
        }
    }

    private func clampSelectedColorIndex() {
        if selectedColorPlayerIndex >= playerLives.count {
            selectedColorPlayerIndex = max(0, playerLives.count - 1)
        }
    }

    @ViewBuilder
    private func layoutPreview(for count: Int) -> some View {
        switch count {
        case 2:
            VStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.2))
                    .frame(height: 26)
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.2))
                    .frame(height: 26)
            }
            .frame(height: 60)

        case 3:
            VStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.2))
                    .frame(height: 24)

                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.2))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.2))
                }
                .frame(height: 24)
            }
            .frame(height: 60)

        default:
            VStack(spacing: 6) {
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.2))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.2))
                }
                .frame(height: 24)

                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.2))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.2))
                }
                .frame(height: 24)
            }
            .frame(height: 60)
        }
    }

    private func resetGame() {
        playerLives = Array(repeating: startingLife, count: playerLives.count)
    }

    private func rollDie(_ sides: Int) {
        let result = Int.random(in: 1...sides)
        toolResultTitle = "Rolled d\(sides)"
        toolResultValue = "\(result)"
        addToHistory("d\(sides): \(result)")
    }

    private func flipCoin() {
        let result = Bool.random() ? "Heads" : "Tails"
        toolResultTitle = "Coin Flip"
        toolResultValue = result
        addToHistory("Coin: \(result)")
    }

    private func rollAllChampionDice() {
        var results: [String] = []

        for index in championDice.indices {
            championDice[index].isActive = true
            let rolled = championDice[index].roll()
            results.append("d\(championDice[index].sides)=\(rolled)")
        }

        let joined = results.joined(separator: ", ")
        addToHistory("Champion \(selectedChampion.name): \(joined)")
    }

    private func applyStartingLife() {
        if let value = Int(newStartingLife), value > 0 {
            startingLife = value
            playerLives = Array(repeating: value, count: playerLives.count)
            showLifeEditor = false
        }
    }

    private func addToHistory(_ entry: String) {
        rollHistory.insert(entry, at: 0)
        if rollHistory.count > 20 {
            rollHistory.removeLast()
        }
    }
}

struct TwoPlayerLayout: View {
    @Binding var playerLives: [Int]
    let lifeColors: [Color]

    var body: some View {
        VStack(spacing: 0) {
            PlayerPanel(
                life: binding(for: 0),
                imageName: "eternia_top_bg",
                rotation: .degrees(180),
                lifeColor: color(for: 0)
            )

            PlayerPanel(
                life: binding(for: 1),
                imageName: "eternia_bottom_bg",
                rotation: .degrees(0),
                lifeColor: color(for: 1)
            )
        }
    }

    private func binding(for index: Int) -> Binding<Int> {
        Binding(
            get: { index < playerLives.count ? playerLives[index] : 20 },
            set: { newValue in
                if index < playerLives.count {
                    playerLives[index] = newValue
                }
            }
        )
    }

    private func color(for index: Int) -> Color {
        index < lifeColors.count ? lifeColors[index] : .white
    }
}

struct ThreePlayerLayout: View {
    @Binding var playerLives: [Int]
    let lifeColors: [Color]

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                PlayerPanel(
                    life: binding(for: 0),
                    imageName: "eternia_top_bg",
                    rotation: .degrees(180),
                    lifeColor: color(for: 0)
                )
                .frame(height: geo.size.height * 0.5)

                HStack(spacing: 0) {
                    PlayerPanel(
                        life: binding(for: 1),
                        imageName: "eternia_left_bg",
                        rotation: .degrees(-90),
                        lifeColor: color(for: 1)
                    )

                    PlayerPanel(
                        life: binding(for: 2),
                        imageName: "eternia_right_bg",
                        rotation: .degrees(90),
                        lifeColor: color(for: 2)
                    )
                }
                .frame(height: geo.size.height * 0.5)
            }
        }
    }

    private func binding(for index: Int) -> Binding<Int> {
        Binding(
            get: { index < playerLives.count ? playerLives[index] : 20 },
            set: { newValue in
                if index < playerLives.count {
                    playerLives[index] = newValue
                }
            }
        )
    }

    private func color(for index: Int) -> Color {
        index < lifeColors.count ? lifeColors[index] : .white
    }
}

struct FourPlayerLayout: View {
    @Binding var playerLives: [Int]
    let lifeColors: [Color]

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    PlayerPanel(
                        life: binding(for: 0),
                        imageName: "eternia_top_left_bg",
                        rotation: .degrees(-90),
                        lifeColor: color(for: 0)
                    )

                    PlayerPanel(
                        life: binding(for: 1),
                        imageName: "eternia_top_right_bg",
                        rotation: .degrees(90),
                        lifeColor: color(for: 1)
                    )
                }
                .frame(height: geo.size.height * 0.5)

                HStack(spacing: 0) {
                    PlayerPanel(
                        life: binding(for: 2),
                        imageName: "eternia_bottom_left_bg",
                        rotation: .degrees(-90),
                        lifeColor: color(for: 2)
                    )

                    PlayerPanel(
                        life: binding(for: 3),
                        imageName: "eternia_bottom_right_bg",
                        rotation: .degrees(90),
                        lifeColor: color(for: 3)
                    )
                }
                .frame(height: geo.size.height * 0.5)
            }
        }
    }

    private func binding(for index: Int) -> Binding<Int> {
        Binding(
            get: { index < playerLives.count ? playerLives[index] : 20 },
            set: { newValue in
                if index < playerLives.count {
                    playerLives[index] = newValue
                }
            }
        )
    }

    private func color(for index: Int) -> Color {
        index < lifeColors.count ? lifeColors[index] : .white
    }
}

struct PlayerPanel: View {
    @Binding var life: Int
    let imageName: String
    let rotation: Angle
    let lifeColor: Color

    private var isSideways: Bool {
        abs(rotation.degrees) == 90
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                BackgroundPanel(imageName: imageName)

                if isSideways {
                    ZStack {
                        Text("\(life)")
                            .font(.system(size: sidewaysFontSize(for: geo.size), weight: .light))
                            .foregroundColor(lifeColor)
                            .shadow(color: .black.opacity(0.6), radius: 2)
                            .minimumScaleFactor(0.25)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .center)

                        HStack {
                            EdgeCircleButton(icon: "minus") {
                                life -= 1
                            }

                            Spacer()

                            EdgeCircleButton(icon: "plus") {
                                life += 1
                            }
                        }
                        .padding(.horizontal, 10)
                    }
                } else {
                    HStack {
                        CircleButton(icon: "minus") {
                            life -= 1
                        }

                        Spacer()

                        Text("\(life)")
                            .font(.system(size: uprightFontSize(for: geo.size), weight: .light))
                            .foregroundColor(lifeColor)
                            .shadow(color: .black.opacity(0.6), radius: 2)
                            .minimumScaleFactor(0.35)
                            .lineLimit(1)

                        Spacer()

                        CircleButton(icon: "plus") {
                            life += 1
                        }
                    }
                    .padding(.horizontal, 24)
                }
            }
            .rotationEffect(rotation)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
    }

    private func uprightFontSize(for size: CGSize) -> CGFloat {
        let shortest = min(size.width, size.height)
        return max(44, min(120, shortest * 0.42))
    }

    private func sidewaysFontSize(for size: CGSize) -> CGFloat {
        let longest = max(size.width, size.height)
        return max(34, min(64, longest * 0.18))
    }
}

struct BackgroundPanel: View {
    let imageName: String

    var body: some View {
        ZStack {
            if UIImage(named: imageName) != nil {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .clipped()
            } else {
                LinearGradient(
                    colors: [Color.gray.opacity(0.9), Color.black],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }

            Color.black.opacity(0.25)
        }
    }
}

struct ControlBar: View {
    let onReset: () -> Void
    let onShowTools: () -> Void
    let onShowPlayers: () -> Void
    let onShowLifeEditor: () -> Void
    let onShowColors: () -> Void
    let onShowChampionMode: () -> Void

    var body: some View {
        ZStack {
            Color.gray.opacity(0.18)

            HStack {
                SmallIconButton(systemName: "arrow.counterclockwise", action: onReset)

                Spacer()

                SmallIconButton(systemName: "die.face.5", action: onShowTools)

                Spacer()

                SmallIconButton(systemName: "shield.lefthalf.filled", action: onShowChampionMode)

                Spacer()
                    .frame(width: 40)

                Spacer()
                    .frame(width: 40)

                SmallIconButton(systemName: "person.2", action: onShowPlayers)

                Spacer()

                SmallIconButton(systemName: "heart.circle", action: onShowLifeEditor)

                Spacer()

                SmallIconButton(systemName: "paintpalette", action: onShowColors)
            }
            .padding(.horizontal, 18)

            Circle()
                .fill(Color.yellow)
                .frame(width: 56, height: 56)
                .overlay(
                    Text("E")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                )
        }
        .frame(height: 88)
        .overlay(
            Rectangle()
                .fill(Color.white.opacity(0.18))
                .frame(height: 1),
            alignment: .top
        )
        .overlay(
            Rectangle()
                .fill(Color.white.opacity(0.18))
                .frame(height: 1),
            alignment: .bottom
        )
    }
}

struct CircleButton: View {
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 28, weight: .medium))
                .foregroundColor(.white.opacity(0.95))
                .frame(width: 68, height: 68)
                .background(Color.black.opacity(0.10))
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.55), lineWidth: 2)
                )
        }
    }
}

struct EdgeCircleButton: View {
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(.white.opacity(0.95))
                .frame(width: 48, height: 48)
                .background(Color.black.opacity(0.12))
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.5), lineWidth: 1.5)
                )
        }
    }
}

struct SmallIconButton: View {
    let systemName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 24))
                .foregroundColor(.white.opacity(0.92))
                .frame(width: 34, height: 34)
        }
    }
}

struct DiceButton: View {
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

struct LifeColorChoice: View {
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Circle()
                .fill(color)
                .frame(width: 44, height: 44)
                .overlay(
                    Circle()
                        .stroke(isSelected ? Color.yellow : Color.white.opacity(0.3), lineWidth: isSelected ? 3 : 1)
                )
        }
    }
}

struct ChampionDieView: View {
    @Binding var die: ChampionDie
    let onReroll: () -> Void
    let onUpgrade: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(die.isActive ? Color.white : Color.gray.opacity(0.45))
                    .frame(height: 88)

                VStack(spacing: 4) {
                    Text("d\(die.sides)")
                        .font(.headline)
                        .foregroundColor(.black)

                    Text("\(die.currentValue)")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.black)
                }
            }

            Text(die.isActive ? "Active" : "Spent")
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
        }
        .onTapGesture(count: 2) {
            onUpgrade()
        }
        .onLongPressGesture {
            onReroll()
        }
        .onTapGesture {
            die.isActive.toggle()
        }
    }
}

struct PopupCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()

            content
                .padding(24)
                .background(Color.black.opacity(0.92))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .shadow(radius: 12)
                .padding(.horizontal, 24)
        }
    }
}

struct Champion: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let diceSides: [Int]

    func makeDice() -> [ChampionDie] {
        diceSides.map { sides in
            ChampionDie(sides: sides, currentValue: Int.random(in: 1...sides), isActive: true)
        }
    }

    static let sampleChampions: [Champion] = [
        Champion(name: "Valyros", diceSides: [6, 6, 8, 10, 12]),
        Champion(name: "Kaivara", diceSides: [4, 6, 8, 8, 12]),
        Champion(name: "Threxion", diceSides: [6, 8, 10, 10, 20]),
        Champion(name: "Stabilizer", diceSides: [4, 4, 6, 8, 12])
    ]
}

struct ChampionDie: Identifiable, Hashable {
    let id = UUID()
    var sides: Int
    var currentValue: Int
    var isActive: Bool

    mutating func roll() -> Int {
        currentValue = Int.random(in: 1...sides)
        return currentValue
    }

    mutating func upgrade() {
        let steps = [4, 6, 8, 10, 12, 20]
        if let currentIndex = steps.firstIndex(of: sides), currentIndex < steps.count - 1 {
            sides = steps[currentIndex + 1]
            currentValue = min(currentValue, sides)
        }
    }
}

#Preview {
    ContentView()
}
