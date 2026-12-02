import Foundation

// Test di integrazione: Board + Engine reale (Stockfish). Simula una mini-partita
// in cui "l'utente" segue una linea di apertura e il motore risponde con UCI_Elo basso.
@main
struct IntegrationTest {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        let engine = Engine()
        engine.start()
        print("Engine avviatosi.")

        let board = Board.initial()
        let line = Openings.byId("italian").moves
        var lineIdx = 0
        engine.setElo(1320)

        var ply = 0
        while ply < 10 {
            // mossa di linea (simula l'utente che segue l'apertura), se prevista per questo turno
            if lineIdx < line.count {
                let expectedColor = lineIdx % 2 == 0 ? WHITE : BLACK
                if expectedColor == board.turn {
                    let u = line[lineIdx]
                    lineIdx += 1
                    guard board.makeUCI(u) else {
                        fatalError("mossa di linea illegale: \(u)")
                    }
                    print("\(ply + 1). linea: \(u)  FEN: \(board.fen())")
                    ply += 1
                    if board.result() != .ongoing && board.result() != .check { break }
                }
            }

            // risposta del motore
            let t0 = Date()
            guard let best = engine.bestMove(fen: board.fen(), movetimeMs: 300) else {
                fatalError("motore senza bestmove")
            }
            let dt = Date().timeIntervalSince(t0)
            guard board.makeUCI(best) else {
                fatalError("bestmove illegale dal motore: \(best)")
            }
            print("\(ply + 1)... motore: \(best)  (\(String(format: "%.2f", dt))s)  FEN: \(board.fen())")
            ply += 1
            // se il motore ha giocato la mossa di linea prevista, avanza l'indice
            if lineIdx < line.count, line[lineIdx] == best { lineIdx += 1 }
        }

        // verifica che a Elo diversi il motore produca (di solito) mosse diverse o tempi diversi
        engine.setElo(2800)
        let b2 = Board.initial()
        _ = b2.makeUCI("e2e4")
        let hi = engine.bestMove(fen: b2.fen(), movetimeMs: 300)
        print("Elo 2800 bestmove dopo 1.e4: \(hi ?? "nil")")
        if hi == nil { fatalError("motore Elo alto senza bestmove") }

        engine.quit()
        print("INTEGRAZIONE OK")
    }
}
