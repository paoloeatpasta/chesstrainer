import Foundation

@main
struct Probe2 {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        let e = Engine()
        e.start()
        print("--- dopo start, provo bestmove su startpos ---")
        let b = Board.initial()
        print("fen: \(b.fen())")
        let m = e.bestMove(fen: b.fen(), movetimeMs: 300)
        print("bestmove 1: \(m ?? "nil")")
        // secondo bestmove: come nel test, dopo una mossa di linea
        _ = b.makeUCI("e2e4")
        print("fen dopo e2e4: \(b.fen())")
        let m2 = e.bestMove(fen: b.fen(), movetimeMs: 300)
        print("bestmove 2 (dopo e4): \(m2 ?? "nil")")
        e.quit()
    }
}
