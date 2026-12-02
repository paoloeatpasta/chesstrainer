import Foundation

@main
struct Probe3 {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        let e = Engine()
        e.start()
        print("== bestmove #1 (startpos) ==")
        print("-> \(e.bestMove(fen: Board.initial().fen(), movetimeMs: 300) ?? "nil")")
        print("== bestmove #2 (dopo e2e4) ==")
        let b = Board.initial()
        _ = b.makeUCI("e2e4")
        let r = e.bestMove(fen: b.fen(), movetimeMs: 300)
        print("-> \(r ?? "nil")")
        print("board.turn dopo: \(b.turn == WHITE ? "w" : "b"), legal per nero: \(b.legalMoves().count)")
        if let r, !b.legalMoves().contains(where: { $0.uci == r }) {
            print("IL MOTORE HA RITORNATO MOSSA ILLEGALE: \(r)")
            print("legali: \(b.legalMoves().map { $0.uci })")
        }
        e.quit()
    }
}
