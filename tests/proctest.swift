import Foundation

// Replica esatta del reader thread di Engine.start(), ma in isolation.
@main
struct ProcTest {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        let path = "/Users/paoloderrico/.hermes/cache/scratch/stockfish/stockfish-macos-universal"
        let p = Process()
        p.executableURL = URL(fileURLWithPath: path)
        let input = Pipe(); let output = Pipe()
        p.standardInput = input; p.standardOutput = output; p.standardError = Pipe()
        try! p.run()
        print("processo avviato")
        var buffer = ""
        let lock = NSLock()
        let t = Thread {
            let fh = output.fileHandleForReading
            while true {
                let data = fh.availableData
                if data.isEmpty {
                    Thread.sleep(forTimeInterval: 0.002)
                    if p.isRunning == false { break }
                    continue
                }
                if let s = String(data: data, encoding: .utf8) {
                    lock.lock(); buffer += s; lock.unlock()
                }
            }
            print("reader thread terminato")
        }
        t.start()
        func send(_ s: String) { try? input.fileHandleForWriting.write(contentsOf: (s + "\n").data(using: .utf8)!) }
        func readLine(_ timeout: TimeInterval) -> String? {
            let deadline = Date().addingTimeInterval(timeout)
            while Date() < deadline {
                lock.lock()
                if let idx = buffer.firstIndex(of: "\n") {
                    let line = String(buffer[buffer.startIndex..<idx]).trimmingCharacters(in: .whitespacesAndNewlines)
                    buffer.removeSubrange(buffer.startIndex...idx)
                    lock.unlock()
                    if !line.isEmpty { return line }
                    continue
                }
                lock.unlock()
                Thread.sleep(forTimeInterval: 0.002)
            }
            return nil
        }
        send("uci")
        var got = false
        let dl = Date().addingTimeInterval(8)
        while Date() < dl, let l = readLine(max(0.1, dl.timeIntervalSinceNow)) {
            print("RICEVUTO: \(l)")
            if l.contains("uciok") { got = true; break }
        }
        print(got ? "UCI OK — il reader thread funziona" : "TIMEOUT uciok")
        send("quit")
        p.terminate()
    }
}
