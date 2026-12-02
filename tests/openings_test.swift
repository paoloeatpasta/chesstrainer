import Foundation

@main
struct OpeningsTest {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        var fail = 0
        for o in Openings.all {
            let b = Board.initial()
            var ok = true
            for u in o.moves {
                if !b.makeUCI(u) {
                    print("ILLEGALE in \(o.id) (\(o.name)): \(u)  FEN prima: \(b.fen())")
                    ok = false
                    fail += 1
                    break
                }
            }
            if ok {
                let r = b.result()
                print("OK \(o.id) — \(o.name) — \(o.moves.count) mosse, fine: \(r)")
            }
        }
        if fail > 0 { fatalError("\(fail) linee con mosse illegali") }
        print("TUTTE LE \(Openings.all.count) LINEE VALIDE")
    }
}
