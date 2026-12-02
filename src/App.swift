import SwiftUI
import Foundation

struct ChessTrainerApp: App {
    @StateObject private var game = GameModel()

    var body: some Scene {
        WindowGroup("Chess Trainer") {
            ContentView()
                .environmentObject(game)
                .frame(minWidth: 1020, minHeight: 660)
                .onDisappear { game.stopEngine() }
        }
    }
}

@main
struct Launcher {
    static func main() {
        ChessTrainerApp.main()
    }
}

struct PieceUI: Identifiable {
    let id: Int
    let sq: Int
    let piece: Int
}


final class GameModel: ObservableObject {
    @Published var board = Board.initial()
    @Published var moves: [Move] = []
    @Published var selectedElo: Int = 1500
    @Published var selectedOpeningId: String = "free"
    @Published var playerColor: Int = WHITE
    @Published var message: String = ""
    @Published var gameOver: String? = nil
    @Published var thinking = false
    @Published var lastMove: (Int, Int)? = nil
    @Published var moveHistoryText: String = ""
    /// Storico posizioni: history[0] = iniziale, history[ultima] = live
    @Published var history: [Board] = [Board.initial()]
    /// 0 = live; >0 = quante mosse indietro stai rivendo
    @Published var reviewOffset = 0
    /// Pezzi con ID stabile, per animare gli spostamenti
    @Published var pieceViews: [PieceUI] = []
    private var pieceIds: [Int: Int] = [:]
    private var nextPieceId = 1
    /// true = scacchiera girata (si gioca col Nero, nero in basso)
    @Published var boardFlipped = false

    let eloOptions = [700, 800, 900, 1000, 1100, 1200, 1300, 1320, 1400, 1500, 1600, 1700, 1800, 1900, 2000, 2100, 2200, 2300, 2400, 2500, 2600, 2700, 2800, 3000, 3190]

    let engine = Engine()
    private var moveSANs: [String] = []
    private var lineMoves: [String] = []
    private var lineIndex = 0
    private var engineStarted = false

    init() {
        engineStarted = true
        message = L10n.shared.t("hint")
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.engine.start()
        }
        // aggiorna i testi quando cambia la lingua
        NotificationCenter.default.addObserver(forName: .languageChanged, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            if self.message.isEmpty || self.gameOver != nil {
                self.message = self.gameOver ?? L10n.shared.t("hint")
            } else {
                self.newGameMessage()
            }
        }
    }

    private func newGameMessage() {
        message = opening.id == "free"
            ? L10n.shared.f("freeGame", colorName(playerColor))
            : L10n.shared.f("training", L10n.shared.openingName(opening.id, italian: opening.name), colorName(playerColor))
    }

    var opening: OpeningLine { Openings.byId(selectedOpeningId) }

    /// Board attualmente mostrato (live oppure in revisione).
    var displayedBoard: Board {
        let idx = max(0, history.count - 1 - reviewOffset)
        return history[idx]
    }

    var isReviewing: Bool { reviewOffset > 0 }

    var reviewInfo: String {
        if reviewOffset == 0 { return "" }
        let shown = history.count - reviewOffset
        let word = shown == 1 ? L10n.shared.t("moveOne") : L10n.shared.t("moveMany")
        return L10n.shared.f("review", shown, word, history.count - 1)
    }

    func goBack() { reviewOffset = min(reviewOffset + 1, history.count - 1) }
    func goForward() { reviewOffset = max(0, reviewOffset - 1) }
    func goLive() { reviewOffset = 0 }

    /// Pezzi NERI catturati dal Bianco, per valore decrescente.
    var capturedByWhite: [Int] { capturedPieces(of: BLACK) }
    /// Pezzi BIANCHI catturati dal Nero, per valore decrescente.
    var capturedByBlack: [Int] { capturedPieces(of: WHITE) }

    static let pieceValue: [Int: Int] = [1: 1, 2: 3, 3: 3, 4: 5, 5: 9]

    /// Punteggio materiale: positivo = Bianco in vantaggio, negativo = Nero in vantaggio.
    var materialScore: Int {
        let whiteLost = capturedByBlack.reduce(0) { $0 + (GameModel.pieceValue[typeOf($1)] ?? 0) }
        let blackLost = capturedByWhite.reduce(0) { $0 + (GameModel.pieceValue[typeOf($1)] ?? 0) }
        return blackLost - whiteLost
    }

    var materialText: String {
        let s = materialScore
        if s > 0 { return L10n.shared.f("matWhite", s) }
        if s < 0 { return L10n.shared.f("matBlack", -s) }
        return L10n.shared.t("even")
    }

    func colorName(_ c: Int) -> String {
        L10n.shared.t(c == WHITE ? "white" : "black")
    }

    private func capturedPieces(of color: Int) -> [Int] {
        let initialCount: [Int: Int] = [1: 8, 2: 2, 3: 2, 4: 2, 5: 1]
        var result: [Int] = []
        for t in [5, 4, 3, 2, 1] {
            let now = (0..<64).filter { board.sq[$0] == makePiece(t, color) }.count
            let missing = (initialCount[t] ?? 1) - now
            for _ in 0..<max(0, missing) { result.append(makePiece(t, color)) }
        }
        return result
    }

    func stopEngine() { engine.quit() }

    // MARK: - Tracciamento pezzi con ID stabile (per le animazioni)

    func initPieces() {
        pieceIds = [:]
        nextPieceId = 1
        pieceViews = []
        for sq in 0..<64 where board.sq[sq] != 0 {
            pieceIds[sq] = nextPieceId
            pieceViews.append(PieceUI(id: nextPieceId, sq: sq, piece: board.sq[sq]))
            nextPieceId += 1
        }
    }

    private func rebuildPieces() {
        var list: [PieceUI] = []
        var ids: [Int: Int] = [:]
        for sq in 0..<64 where board.sq[sq] != 0 {
            let id = pieceIds[sq] ?? nextPieceId
            if pieceIds[sq] == nil { nextPieceId += 1 }
            ids[sq] = id
            list.append(PieceUI(id: id, sq: sq, piece: board.sq[sq]))
        }
        pieceIds = ids
        pieceViews = list
    }

    /// Applica una mossa preservando l'ID del pezzo che si muove (così SwiftUI anima lo spostamento).
    @discardableResult
    func applyMoveAnimated(_ m: Move) -> Bool {
        guard board.legalMoves().contains(m) else { return false }
        let from = m.from, to = m.to
        let movingId = pieceIds[from]
        let movingPiece = board.sq[from]
        // cattura en passant
        var capturedSq: Int? = board.sq[to] != 0 ? to : nil
        if capturedSq == nil, typeOf(movingPiece) == 1, to == board.ep, from % 8 != to % 8 {
            capturedSq = to + (board.turn == WHITE ? -8 : 8)
        }
        // arrocco: sposta anche la torre
        var rookFrom: Int? = nil, rookTo: Int? = nil
        if typeOf(movingPiece) == 6, abs(to - from) == 2 {
            switch to {
            case 6:  rookFrom = 7;  rookTo = 5
            case 2:  rookFrom = 0;  rookTo = 3
            case 62: rookFrom = 63; rookTo = 61
            case 58: rookFrom = 56; rookTo = 59
            default: break
            }
        }
        board.apply(m)
        // cattura: rimuovi l'ID del pezzo catturato (se non è la stessa casella di arrivo)
        if let c = capturedSq, c != to { pieceIds[c] = nil }
        // poi assegna l'ID stabile all'attaccante: così scivola animato anche sulla casella occupata
        if let id = movingId { pieceIds[to] = id }
        pieceIds[from] = nil
        if let rf = rookFrom, let rt = rookTo, let rid = pieceIds[rf] {
            pieceIds[rt] = rid
            pieceIds[rf] = nil
        }
        // aggiorna dentro withAnimation: così TUTTI i pezzi con id stabile (anche l'attaccante
        // in caso di cattura) scivolano animati sulla nuova casella
        withAnimation(.spring(response: 0.34, dampingFraction: 0.8)) {
            rebuildPieces()
        }
        return true
    }

    private func pushHistory() {
        history.append(board.clone())
    }

    func newGame() {
        board = Board.initial()
        moves = []
        moveSANs = []
        history = [board.clone()]
        reviewOffset = 0
        initPieces()
        lastMove = nil
        gameOver = nil
        thinking = false
        lineMoves = opening.moves
        lineIndex = 0
        playerColor = opening.playerSide
        boardFlipped = (playerColor == BLACK)
        message = opening.id == "free"
            ? L10n.shared.f("freeGame", colorName(playerColor))
            : L10n.shared.f("training", L10n.shared.openingName(opening.id, italian: opening.name), colorName(playerColor))
        refreshHistory()
        if playerColor == BLACK, lineIndex < lineMoves.count {
            playLineMove(lineMoves[lineIndex])
            lineIndex += 1
        }
        if board.turn != playerColor {
            thinking = true
            engineTurn()
        }
    }

    private func playLineMove(_ uci: String) {
        guard let mv = Move(uci: uci) else { return }
        let san = board.san(for: mv)
        guard applyMoveAnimated(mv) else { return }
        pushHistory()
        moves.append(mv)
        moveSANs.append(san)
        lastMove = (mv.from, mv.to)
        refreshHistory()
    }

    func userMove(_ m: Move) {
        guard gameOver == nil, !thinking, board.turn == playerColor, !isReviewing else { return }
        let san = board.san(for: m)
        guard applyMoveAnimated(m) else { return }
        pushHistory()
        moves.append(m)
        moveSANs.append(san)
        lastMove = (m.from, m.to)
        refreshHistory()
        evaluateEnd()
        guard gameOver == nil else { return }
        if opening.id != "free" {
            while lineIndex < lineMoves.count {
                let expectedColor = lineIndex % 2 == 0 ? WHITE : BLACK
                if expectedColor == playerColor { lineIndex += 1 } else { break }
            }
        }
        thinking = true
        // 1 secondo di pausa dopo la mossa dell'utente, poi il motore risponde
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.engineTurn()
        }
    }

    private func engineTurn() {
        let fen = board.fen()
        let elo = selectedElo
        let movetime = max(150, 1400 - (elo - 1320) * 2)
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            self.engine.setElo(elo)
            self.engine.setStrength(elo: elo)
            var uci: String? = nil
            if self.opening.id != "free", self.lineIndex < self.lineMoves.count {
                let expectedColor = self.lineIndex % 2 == 0 ? WHITE : BLACK
                if expectedColor != self.playerColor, self.board.turn == expectedColor {
                    uci = self.lineMoves[self.lineIndex]
                    self.lineIndex += 1
                }
            }
            if uci == nil {
                uci = self.engine.bestMove(fen: fen, movetimeMs: movetime)
            }
            DispatchQueue.main.async {
                guard let uci, let mv = Move(uci: uci) else {
                    self.message = L10n.shared.t("engineNoReply")
                    self.thinking = false
                    return
                }
                let san = self.board.san(for: mv)
                guard self.applyMoveAnimated(mv) else { self.thinking = false; return }
                self.pushHistory()
                self.moves.append(mv)
                self.moveSANs.append(san)
                self.lastMove = (mv.from, mv.to)
                self.refreshHistory()
                self.evaluateEnd()
                // 1 secondo di pausa dopo la mossa del motore prima di riabilitare i clic
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.thinking = false
                }
            }
        }
    }

    private func evaluateEnd() {
        switch board.result() {
        case .checkmate(let w):
            gameOver = w == playerColor ? L10n.shared.t("mateWin") : L10n.shared.t("mateLose")
        case .stalemate:
            gameOver = L10n.shared.t("stalemate")
        case .fiftyMoveDraw:
            gameOver = L10n.shared.t("fifty")
        default:
            break
        }
        if let g = gameOver { message = g }
    }

    func refreshHistory() {
        var text = ""
        for i in stride(from: 0, to: moveSANs.count, by: 2) {
            let n = i / 2 + 1
            let w = moveSANs[i]
            let b = i + 1 < moveSANs.count ? moveSANs[i + 1] : ""
            text += "\(n). \(w)  \(b)\n"
        }
        moveHistoryText = text
    }
}

/// Banner di fine partita con animazione: rimbalzo + dissolvenza in entrata.
struct EndGameBanner: View {
    let text: String
    let won: Bool
    @State private var scale: CGFloat = 0.3
    @State private var opacity: Double = 0.0

    var body: some View {
        Text(text)
            .font(.title2.bold())
            .foregroundColor(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(won ? Color.green.opacity(0.9) : Color.red.opacity(0.9))
            .cornerRadius(12)
            .scaleEffect(scale)
            .opacity(opacity)
            .onAppear {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) {
                    scale = 1.0
                    opacity = 1.0
                }
            }
    }
}

struct ContentView: View {
    @EnvironmentObject var game: GameModel
    @State private var selected: Int? = nil
    @State private var legalTargets: [Move] = []
    @State private var openingSearch = ""

    let light = Color(red: 0.95, green: 0.88, blue: 0.77)
    let dark = Color(red: 0.40, green: 0.31, blue: 0.22)

    var body: some View {
        HStack(spacing: 16) {
            VStack(spacing: 10) {
                boardView
                reviewControls
            }
            sidePanel
                .frame(width: 330)
        }
        .padding()
    }

    var boardView: some View {
        let size: CGFloat = 580
        let cell = size / 8
        let squares = Array(0..<64)
        let shown = game.displayedBoard
        return ZStack(alignment: .topLeading) {
            ForEach(squares, id: \.self) { i in
                let (x, y) = screenPos(of: i, cell: cell)
                let f = i % 8, r = i / 8
                Rectangle()
                    .fill((f + r) % 2 == 0 ? light : dark)
                    .frame(width: cell, height: cell)
                    .position(x: x, y: y)
            }
            // Evidenzia la casella del re sotto scacco (rosso pulsante)
            if !game.isReviewing, game.board.inCheck(game.board.turn) {
                let ksq = game.board.kingSq(game.board.turn)
                let (kx, ky) = screenPos(of: ksq, cell: cell)
                Rectangle()
                    .fill(Color.red.opacity(0.55))
                    .frame(width: cell, height: cell)
                    .position(x: kx, y: ky)
            }
            if !game.isReviewing, let lm = game.lastMove {
                ForEach([lm.0, lm.1], id: \.self) { sq in
                    let (x, y) = screenPos(of: sq, cell: cell)
                    Rectangle()
                        .fill(Color.yellow.opacity(0.35))
                        .frame(width: cell, height: cell)
                        .position(x: x, y: y)
                }
            }
            // Pezzi con ID stabile: SwiftUI anima lo spostamento (anche sulle catture).
            // In revisione gli ID sono diversi a ogni posizione → niente animazione (snap istantaneo).
            ForEach(game.isReviewing ? shownPieces(shown) : game.pieceViews) { pv in
                let (x, y) = screenPos(of: pv.sq, cell: cell)
                pieceView(pv.piece, cell: cell)
                    .frame(width: cell, height: cell)
                    .allowsHitTesting(false)
                    .position(x: x, y: y)
                    .id(pv.id)
                    .animation(game.isReviewing ? nil : .spring(response: 0.34, dampingFraction: 0.8), value: pv.sq)
            }
            // Preview mosse legali del pezzo selezionato (punti verdi / anelli verdi per catture)
            if !game.isReviewing, let s = selected {
                ForEach(legalTargets, id: \.self) { m in
                    let (x, y) = screenPos(of: m.to, cell: cell)
                    let isCapture = shown.sq[m.to] != 0 || (typeOf(shown.sq[s]) == 1 && m.to == shown.ep && s % 8 != m.to % 8)
                    ZStack {
                        if isCapture {
                            Circle()
                                .stroke(Color.green.opacity(0.95), lineWidth: 5)
                                .frame(width: cell * 0.9, height: cell * 0.9)
                        } else {
                            Circle()
                                .fill(Color.green.opacity(0.5))
                                .frame(width: cell * 0.34, height: cell * 0.34)
                        }
                    }
                    .frame(width: cell, height: cell)
                    .allowsHitTesting(false)
                    .position(x: x, y: y)
                }
                let (sx, sy) = screenPos(of: s, cell: cell)
                Rectangle()
                    .stroke(Color.yellow, lineWidth: 4)
                    .frame(width: cell, height: cell)
                    .allowsHitTesting(false)
                    .position(x: sx, y: sy)
            }
            // Layer di input in cima a tutto
            Rectangle()
                .fill(Color.clear)
                .frame(width: size, height: size)
                .contentShape(Rectangle())
                .allowsHitTesting(true)
                .onTapGesture { loc in
                    handleTap(at: loc, cell: cell)
                }
        }
        .frame(width: size, height: size)
        .overlay(alignment: .bottom) {
            if game.isReviewing {
                Text(game.reviewInfo)
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .padding(8)
                    .background(Color.orange.opacity(0.9))
                    .cornerRadius(8)
                    .padding(.bottom, -28)
            }
        }
    }

    var reviewControls: some View {
        HStack(spacing: 10) {
            Button(action: { game.goBack() }) {
                Label(L10n.shared.t("back"), systemImage: "chevron.left")
            }
            .disabled(game.reviewOffset >= game.history.count - 1)

            Button(action: { game.goForward() }) {
                Label(L10n.shared.t("forward"), systemImage: "chevron.right")
            }
            .disabled(game.reviewOffset == 0)

            Button(action: { game.goLive() }) {
                Label(L10n.shared.t("returnGame"), systemImage: "forward.end")
            }
            .disabled(!game.isReviewing)

            Spacer()
            if game.isReviewing {
                Text(game.reviewInfo)
                    .font(.caption)
                    .foregroundColor(.orange)
            }
        }
        .frame(width: 580)
    }

    /// Pezzi "piatti" da una Board (usati in modalità revisione: niente animazione).
    func shownPieces(_ b: Board) -> [PieceUI] {
        var out: [PieceUI] = []
        for sq in 0..<64 where b.sq[sq] != 0 {
            out.append(PieceUI(id: sq, sq: sq, piece: b.sq[sq]))
        }
        return out
    }

    /// Aperture filtrate dalla casella di ricerca (ignora maiuscole e accenti).
    var filteredOpenings: [OpeningLine] {
        let q = openingSearch.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current).trimmingCharacters(in: .whitespaces)
        if q.isEmpty { return Openings.all }
        return Openings.all.filter {
            $0.name.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current).contains(q)
            || $0.eco.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current).contains(q)
            || $0.id.contains(q)
        }
    }

    /// Converte una casella della board (0..63, a1=0) in coordinate schermo, rispettando il flip.
    func screenPos(of sq: Int, cell: CGFloat) -> (CGFloat, CGFloat) {
        let f = sq % 8, r = sq / 8
        let df = game.boardFlipped ? 7 - f : f
        let dr = game.boardFlipped ? 7 - r : r
        return (CGFloat(df) * cell + cell / 2, CGFloat(7 - dr) * cell + cell / 2)
    }

    /// Converte coordinate schermo (tap) in casella della board, rispettando il flip.
    func boardSq(fromScreen x: CGFloat, _ y: CGFloat, cell: CGFloat) -> Int? {
        let c = Int(x / cell)
        let sr = Int(y / cell)
        guard c >= 0, c < 8, sr >= 0, sr < 8 else { return nil }
        let f = game.boardFlipped ? 7 - c : c
        let r = game.boardFlipped ? sr : 7 - sr
        return r * 8 + f
    }

    func handleTap(at loc: CGPoint, cell: CGFloat) {
        guard !game.isReviewing, game.gameOver == nil else { selected = nil; legalTargets = []; return }
        guard let sq = boardSq(fromScreen: loc.x, loc.y, cell: cell) else { return }
        let b = game.board
        if selected == nil {
            let p = b.sq[sq]
            if p != 0, colorOf(p) == game.playerColor, b.turn == game.playerColor {
                selected = sq
                legalTargets = b.legalMoves().filter { $0.from == sq }
            }
            return
        }
        if let from = selected {
            if from == sq {
                selected = nil; legalTargets = []
                return
            }
            let candidates = legalTargets.filter { $0.to == sq }
            if let m = candidates.first(where: { $0.promo == 0 }) ?? candidates.first {
                game.userMove(m)
                selected = nil; legalTargets = []
                return
            }
            let p = b.sq[sq]
            if p != 0, colorOf(p) == game.playerColor {
                selected = sq
                legalTargets = b.legalMoves().filter { $0.from == sq }
            } else {
                selected = nil; legalTargets = []
            }
        }
    }

    var sidePanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Chess Trainer")
                .font(.largeTitle.bold())

            // Selettore lingua a bandierine
            Picker(L10n.shared.t("language"), selection: Binding(get: { L10n.shared.lang }, set: { L10n.shared.lang = $0 })) {
                ForEach(AppLanguage.allCases) { l in
                    Text("\(l.flag) \(l.nativeName)").tag(l)
                }
            }
            .pickerStyle(.menu)

            Text(L10n.shared.t("eloOpponent"))
                .font(.headline)
            Picker(L10n.shared.t("elo"), selection: $game.selectedElo) {
                ForEach(game.eloOptions, id: \.self) { e in
                    Text("\(e)").tag(e)
                }
            }
            .pickerStyle(.menu)

            Text(L10n.shared.t("openingDefense"))
                .font(.headline)
            TextField(L10n.shared.t("searchPh"), text: $openingSearch)
                .textFieldStyle(.roundedBorder)
                .onChange(of: openingSearch) { _, _ in
                    // se la ricerca filtra e la selezione corrente non è più in lista,
                    // seleziona automaticamente il primo risultato (così il campo resta coerente)
                    if let first = filteredOpenings.first, game.selectedOpeningId != first.id {
                        game.selectedOpeningId = first.id
                    }
                }
            Picker(L10n.shared.t("opening"), selection: $game.selectedOpeningId) {
                ForEach(filteredOpenings, id: \.id) { o in
                    Text(o.localizedLabel).tag(o.id)
                }
            }
            .pickerStyle(.menu)

            Button(action: { game.newGame() }) {
                Label(L10n.shared.t("newGame"), systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Text(game.message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if let g = game.gameOver {
                EndGameBanner(text: g, won: g == L10n.shared.t("mateWin"))
            }

            Divider()

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(L10n.shared.t("captured"))
                        .font(.headline)
                    Spacer()
                    Text(game.materialText)
                        .font(.headline.bold())
                        .foregroundColor(game.materialScore == 0 ? .secondary : .primary)
                }
                HStack(spacing: 6) {
                    Text(L10n.shared.t("byWhite"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    capturedRow(game.capturedByWhite)
                    Spacer()
                }
                HStack(spacing: 6) {
                    Text(L10n.shared.t("byBlack"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    capturedRow(game.capturedByBlack)
                    Spacer()
                }
            }

            Divider()

            Text(L10n.shared.t("moves"))
                .font(.headline)
            ScrollView {
                Text(game.moveHistoryText)
                    .font(.system(.body, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: .infinity)

            HStack {
                Text(L10n.shared.f("turn", game.colorName(game.board.turn)))
                Spacer()
                Text(L10n.shared.f("youPlay", game.colorName(game.playerColor)))
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding()
    }

    func capturedRow(_ pieces: [Int]) -> some View {
        let sorted = pieces.sorted { typeOf($0) > typeOf($1) }
        return HStack(spacing: 0) {
            if sorted.isEmpty {
                Text("—")
                    .font(.system(size: 20))
                    .foregroundColor(.secondary)
            } else {
                ForEach(Array(sorted.enumerated()), id: \.offset) { _, p in
                    let filled = ["", "♟", "♞", "♝", "♜", "♛", "♚"][typeOf(p)]
                    let isWhite = colorOf(p) == WHITE
                    ZStack {
                        Text(filled)
                            .font(.system(size: 24, weight: .black))
                            .foregroundColor(isWhite ? .black : .white)
                        Text(filled)
                            .font(.system(size: 21, weight: .black))
                            .foregroundColor(isWhite ? .white : .black)
                    }
                }
            }
        }
    }

    func glyph(_ p: Int) -> String {
        let white = ["", "♙", "♘", "♗", "♖", "♕", "♔"]
        let black = ["", "♟", "♞", "♝", "♜", "♛", "♚"]
        let t = typeOf(p)
        guard t >= 0, t < white.count else { return "?" }
        return colorOf(p) == WHITE ? white[t] : black[t]
    }

    /// Glifo "pieno" per entrambi i colori: bordo spesso + riempimento, così sono visibili su ogni casella.
    func pieceView(_ p: Int, cell: CGFloat) -> some View {
        let filled = ["", "♟", "♞", "♝", "♜", "♛", "♚"][typeOf(p)]
        let isWhite = colorOf(p) == WHITE
        let fillColor: Color = isWhite ? .white : .black
        let edgeColor: Color = isWhite ? .black : .white
        return ZStack {
            // bordo spesso (testo più grande dietro)
            Text(filled)
                .font(.system(size: cell * 0.96, weight: .black))
                .foregroundColor(edgeColor)
            // riempimento sopra
            Text(filled)
                .font(.system(size: cell * 0.88, weight: .black))
                .foregroundColor(fillColor)
        }
    }
}
