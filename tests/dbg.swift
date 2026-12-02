import Foundation

@main
struct Dbg {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        let b = Board(fen: "rnbqk2r/pppp1ppp/4pn2/8/2PP4/2b1P3/PP3PPP/R1BQKBNR w KQkq - 0 5")!
        print("turn: \(b.turn == WHITE ? "w" : "b"), inCheck(w): \(b.inCheck(WHITE))")
        let m = Move(uci: "d2c3")
        print("move: \(m?.uci ?? "nil") from=\(m?.from ?? -1) to=\(m?.to ?? -1) promo=\(m?.promo ?? -1)")
        let legal = b.legalMoves()
        print("num legali: \(legal.count)")
        print("contiene d2c3: \(legal.contains { $0.uci == "d2c3" })")
        print("legali pedoni: \(legal.filter { typeOf(b.sq[$0.from]) == 1 }.map { $0.uci })")
        if let m {
            let c = b.clone()
            c.apply(m)
            print("dopo d2c3: inCheck(w)=\(c.inCheck(WHITE))  FEN=\(c.fen())")
            print("isAttacked(e1=4, by black): \(c.isAttacked(4, by: BLACK))")
        }
    }
}
