import Foundation

@main
struct Probe {
    static func main() {
        let e = Engine()
        print("findPath: \(e.findPath() ?? "nil")")
        e.start()
        print("start() chiamato")
        e.send("position startpos moves e2e4")
        e.send("go movetime 300")
        let deadline = Date().addingTimeInterval(6)
        var lines: [String] = []
        while Date() < deadline {
            if let l = e.readLine(timeout: 1.0) {
                lines.append(l)
                if l.hasPrefix("bestmove") { break }
            }
        }
        print("righe ricevute: \(lines.count)")
        for l in lines.prefix(8) { print("  \(l)") }
        print("...ultime:")
        for l in lines.suffix(3) { print("  \(l)") }
        print("bestMove() directo: \(e.bestMove(fen: Board.initial().fen(), movetimeMs: 300) ?? "nil")")
        e.quit()
    }
}
