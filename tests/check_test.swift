import Foundation

// Test: la casella del re sotto scacco deve essere rilevata correttamente.
@main
struct CheckTest {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        // 1. Posizione iniziale: nessuno è sotto scacco
        var b = Board.initial()
        assert(!b.inCheck(WHITE), "bianco non deve essere sotto scacco all'inizio")
        assert(!b.inCheck(BLACK), "nero non deve essere sotto scacco all'inizio")
        // 2. 1.e4 e5 2.Qh5 → il nero è minacciato? no, ma 2...Nc6 3.Bc4 Nd4?? no.
        //    Scacco semplice: 1.f3 e5 2.g4 Qh4# → scacco matto, nero dà scacco al bianco
        for u in ["f2f3", "e7e5", "g2g4", "d8h4"] {
            guard let mv = Move(uci: u), b.legalMoves().contains(mv) else { print("ILLEGALE \(u)"); exit(1) }
            b.apply(mv)
        }
        // ora tocca al bianco e il bianco è sotto scacco (Qh4#)
        print("turn=\(b.turn == WHITE ? "Bianco" : "Nero"), inCheck(bianco)=\(b.inCheck(WHITE)) (atteso true)")
        guard b.inCheck(WHITE) else { print("FAIL: scacco non rilevato"); exit(1) }
        let ksq = b.kingSq(WHITE)
        print("re bianco su \(sqName(ksq)) (atteso e1)")
        guard ksq == nameToSq("e1") else { print("FAIL: re non su e1"); exit(1) }
        print("CHECK TEST OK")
    }
}
