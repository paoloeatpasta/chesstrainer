import Foundation

// Test del mapping flip: screenPos/boardSq devono essere inverse e coerenti con/without flip.
@main
struct FlipTest {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        let cell: CGFloat = 72.5
        func screenPos(of sq: Int, flipped: Bool) -> (CGFloat, CGFloat) {
            let f = sq % 8, r = sq / 8
            let df = flipped ? 7 - f : f
            let dr = flipped ? 7 - r : r
            return (CGFloat(df) * cell + cell / 2, CGFloat(7 - dr) * cell + cell / 2)
        }
        func boardSq(fromScreen x: CGFloat, _ y: CGFloat, flipped: Bool) -> Int? {
            let c = Int(x / cell)
            let sr = Int(y / cell)
            guard c >= 0, c < 8, sr >= 0, sr < 8 else { return nil }
            let f = flipped ? 7 - c : c
            let r = flipped ? sr : 7 - sr
            return r * 8 + f
        }
        for flipped in [false, true] {
            for sq in 0..<64 {
                let (x, y) = screenPos(of: sq, flipped: flipped)
                let back = boardSq(fromScreen: x, y, flipped: flipped)
                if back != sq {
                    fatalError("flip=\(flipped) sq=\(sq) -> screen (\(x),\(y)) -> back=\(back ?? -1)")
                }
            }
            // angoli: con flip, a1 (0) deve essere in alto a destra (nero in basso = h8 in alto a sinistra)
            let (ax, ay) = screenPos(of: 0, flipped: flipped)
            print("flip=\(flipped): a1 screen=(\(ax),\(ay))")
            if flipped && !(ax > 7 * cell && ay < cell) { fatalError("a1 non in alto a destra con flip") }
            if !flipped && !(ax < cell && ay > 7 * cell) { fatalError("a1 non in basso a sinistra senza flip") }
        }
        print("FLIP TEST OK")
    }
}
