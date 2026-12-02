import Foundation

@main
struct Probe4 {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        // --- replica grezza, senza classe Engine ---
        let path = "/Users/paoloderrico/.hermes/cache/scratch/stockfish/stockfish-macos-universal"
        let p = Process()
        p.executableURL = URL(fileURLWithPath: path)
        let inp = Pipe(); let out = Pipe()
        p.standardInput = inp; p.standardOutput = out; p.standardError = Pipe()
        try! p.run()
        func send(_ s: String) { try? inp.fileHandleForWriting.write(contentsOf: (s + "\n").data(using: .utf8)!) }
        var buf = ""
        func readLine(_ t: TimeInterval) -> String? {
            let dl = Date().addingTimeInterval(t)
            while Date() < dl {
                if let i = buf.firstIndex(of: "\n") {
                    let l = String(buf[buf.startIndex..<i]); buf.removeSubrange(buf.startIndex...i)
                    if !l.isEmpty { return l }
                    continue
                }
                let d = out.fileHandleForReading.availableData
                if !d.isEmpty, let s = String(data: d, encoding: .utf8) { buf += s }
                else { Thread.sleep(forTimeInterval: 0.002) }
            }
            return nil
        }
        func waitFor(_ tok: String, _ t: TimeInterval) {
            let dl = Date().addingTimeInterval(t)
            while Date() < dl, let l = readLine(max(0.1, dl.timeIntervalSinceNow)) {
                if l.contains(tok) { return }
            }
        }
        func go(_ fen: String, _ ms: Int) -> String? {
            send("ucinewgame"); send("position fen \(fen)"); send("go movetime \(ms)")
            let dl = Date().addingTimeInterval(TimeInterval(ms)/1000 + 10)
            while Date() < dl, let l = readLine(max(0.1, dl.timeIntervalSinceNow)) {
                if l.hasPrefix("bestmove") { return l }
            }
            return nil
        }
        send("uci"); waitFor("uciok", 8)
        send("setoption name UCI_LimitStrength value true")
        send("setoption name UCI_Elo value 1320")
        send("isready"); waitFor("readyok", 8)
        print("go #1: \(go(Board.initial().fen(), 300) ?? "nil")")
        let b = Board.initial(); _ = b.makeUCI("e2e4")
        print("go #2: \(go(b.fen(), 300) ?? "nil")")
        print("go #3: \(go(b.fen(), 300) ?? "nil")")
        send("quit"); p.terminate()
    }
}
