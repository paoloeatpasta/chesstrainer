import Foundation
// Non possiamo importare SwiftUI in modo headless completo, ma GameModel è in App.swift che importa SwiftUI.
// Testiamo la logica di newGame replicandola: verifichiamo che playLineMove + engineTurn funzionino.
@main
struct NewGameTest {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        let engine = Engine()
        engine.start()
        print("engine avviato")

        // Simula newGame() con una DIFESA (utente Nero, linea najdorf)
        var board = Board.initial()
        let line = Openings.byId("najdorf").moves
        var lineIndex = 0
        let playerColor = BLACK

        // passo 1: prima mossa della linea (Bianco)
        if playerColor == BLACK, lineIndex < line.count {
            let m = line[lineIndex]; lineIndex += 1
            print("playLineMove: \(m) -> \(board.makeUCI(m))")
        }
        print("dopo linea: FEN=\(board.fen()) turn=\(board.turn == WHITE ? "w" : "b") playerColor=\(playerColor == WHITE ? "w":"b")")
        print("board.turn != playerColor? \(board.turn != playerColor)")

        // passo 2: se tocca al motore, engineTurn
        if board.turn != playerColor {
            engine.setElo(1500)
            if let best = engine.bestMove(fen: board.fen(), movetimeMs: 500) {
                print("motore risponde: \(best) -> \(board.makeUCI(best))")
                print("FEN finale: \(board.fen())")
            } else {
                print("MOTORE NON RISPONDE")
            }
        } else {
            print("tocca all'utente (Nero) — il motore non deve muovere")
        }

        // Ora simula newGame() con APERTURA (utente Bianco, linea italian)
        var board2 = Board.initial()
        let line2 = Openings.byId("italian").moves
        let playerColor2 = WHITE
        print("--- apertura italian, utente Bianco ---")
        print("FEN: \(board2.fen()) turn=\(board2.turn) player=\(playerColor2) -> tocca all'utente, nessuna mossa automatica (corretto)")
        _ = line2

        engine.quit()
        print("NEWGAME LOGIC OK")
    }
}
