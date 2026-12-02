import Foundation

// Debug puntuale delle linee fallite: stampa le mosse legali nel punto di rottura.
@main
struct DbgLines {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        let cases: [(String, [String])] = [
            ("italian_evans", ["e2e4","e7e5","g1f3","b8c6","f1c4","f8c5","b2b4","c5b4","c2c3","b4a5","d2d4","e5d4","c3d4","g8f6"]),
            ("pirc_150", ["e2e4","d7d6","d2d4","g8f6","b1c3","g7g6","f1d3","f8g7","g1f3","e8g8","e2e3","b8d7"]),
            ("carokann_classical_def", ["e2e4","c7c6","d2d4","d7d5","b1c3","d5e4","c3e4","c8f5","e4c3","g8f6","g1f3","f8e7"]),
            ("qindian_def", ["d2d4","g8f6","c2c4","e7e6","g1f3","b8c6","b1d2","f8e7","e1g1","e8g8"]),
            ("dutch_stonewall", ["d2d4","f7f5","e2e3","g8f6","g1f3","e7e6","b1c3","f8e7","c2c4","b8c6"]),
            ("benko", ["d2d4","g8f6","c2c4","c7c5","d4d5","b7b5","c4b5","a7a6","b5a6","c8a6","d7d6"]),
            ("pirc_150_def", ["e2e4","d7d6","d2d4","g8f6","b1c3","g7g6","f1d3","f8g7","g1f3","e8g8","e2e3","b8d7","f1e2","c8e6"]),
        ]
        for (name, moves) in cases {
            let b = Board.initial()
            for u in moves {
                if !b.makeUCI(u) {
                    let legal = b.legalMoves().map { $0.uci }
                    print("=== \(name): ILLEGALE \(u) a FEN \(b.fen())")
                    print("    legali: \(legal)")
                    break
                }
            }
        }
    }
}
