import Foundation
@main
struct BT {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        let e = Engine()
        print("findPath:", e.findPath() ?? "nil")
        e.start()
        let b = Board.initial()
        let m = e.bestMove(fen: b.fen(), movetimeMs: 400)
        print("bestmove dal bundle:", m ?? "nil")
        e.quit()
    }
}
