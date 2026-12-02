import Foundation

// Verifica setStrength(elo:) a vari livelli: Skill Level calcolato e bestmove.
@main
struct StrengthTest {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        let e = Engine()
        e.start()
        let b = Board.initial()
        _ = b.makeUCI("e2e4")
        for elo in [700, 900, 1100, 1300, 1320, 1600, 2000, 2800] {
            e.setStrength(elo: elo)
            let skill = elo >= 1320 ? 20 : max(0, min(20, Int(round(20.0 * Double(elo - 700) / 620.0))))
            let m = e.bestMove(fen: b.fen(), movetimeMs: 350)
            print("elo=\(elo) skill=\(skill) -> \(m ?? "nil")")
        }
        e.quit()
    }
}
