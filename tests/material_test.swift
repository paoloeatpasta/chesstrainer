import Foundation

// Test del punteggio materiale: catture notevoli devono dare il segno giusto.
@main
struct MaterialTest {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        let values: [Int: Int] = [1: 1, 2: 3, 3: 3, 4: 5, 5: 9]
        func score(whiteCaptured: [Int], blackCaptured: [Int]) -> Int {
            let wl = blackCaptured.reduce(0) { $0 + (values[typeOf($1)] ?? 0) }
            let bl = whiteCaptured.reduce(0) { $0 + (values[typeOf($1)] ?? 0) }
            return bl - wl
        }
        // Bianco ha mangiato una torre nera (5) -> +5 per il Bianco
        var s = score(whiteCaptured: [makePiece(4, BLACK)], blackCaptured: [])
        print("Bianco +torre: \(s) (atteso +5)")
        if s != 5 { fatalError("score errato") }
        // Nero ha mangiato donna bianca (9) -> -9 (Nero +9)
        s = score(whiteCaptured: [], blackCaptured: [makePiece(5, WHITE)])
        print("Nero +donna: \(s) (atteso -9)")
        if s != -9 { fatalError("score errato") }
        // pari
        s = score(whiteCaptured: [makePiece(2, BLACK)], blackCaptured: [makePiece(2, WHITE)])
        print("cavallo vs cavallo: \(s) (atteso 0)")
        if s != 0 { fatalError("score errato") }
        print("MATERIAL TEST OK")
    }
}
