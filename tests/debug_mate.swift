import Foundation

@main
struct DebugMate {
    static func main() {
        let f = Board.initial()
        for u in ["f2f3", "e7e5", "g2g4", "d8h4"] {
            let ok = f.makeUCI(u)
            print("\(u) -> applied=\(ok)  FEN=\(f.fen())  legal=\(f.legalMoves().count)  inCheck(turn)=\(f.inCheck(f.turn))")
        }
        print("result: \(f.result())")
        print("king white sq: \(f.kingSq(WHITE))  attacked by black: \(f.isAttacked(f.kingSq(WHITE), by: BLACK))")
        let legal = f.legalMoves().map { $0.uci }
        print("legal moves: \(legal)")
    }
}
