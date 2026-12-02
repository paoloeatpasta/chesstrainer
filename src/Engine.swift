import Foundation

class Engine {
    private var proc: Process?
    private let input = Pipe()
    private let output = Pipe()
    private var buffer = ""
    private let lock = NSLock()
    private var started = false

    func findPath() -> String? {
        if let r = Bundle.main.resourceURL?.appendingPathComponent("stockfish").path,
           FileManager.default.isExecutableFile(atPath: r) { return r }
        let exe = CommandLine.arguments[0]
        let dir = (exe as NSString).deletingLastPathComponent
        for name in ["stockfish", "stockfish-macos-universal"] {
            let p = dir + "/" + name
            if FileManager.default.isExecutableFile(atPath: p) { return p }
        }
        for p in ["/Users/paoloderrico/.hermes/cache/scratch/stockfish/stockfish-macos-universal",
                  "/Users/paoloderrico/ChessTrainer/stockfish"] {
            if FileManager.default.isExecutableFile(atPath: p) { return p }
        }
        return nil
    }

    func start() {
        guard !started else { return }
        guard let path = findPath() else {
            print("ERRORE: binario stockfish non trovato")
            return
        }
        let p = Process()
        p.executableURL = URL(fileURLWithPath: path)
        p.standardInput = input
        p.standardOutput = output
        p.standardError = Pipe()
        do {
            try p.run()
        } catch {
            print("ERRORE avvio stockfish: \(error)")
            return
        }
        proc = p
        started = true
        // reader thread: usa availableData + sleep, come nella replica grezza che funziona
        Thread { [weak self] in
            guard let self else { return }
            let fh = self.output.fileHandleForReading
            while true {
                let data = fh.availableData
                if data.isEmpty {
                    Thread.sleep(forTimeInterval: 0.002)
                    if self.proc?.isRunning == false { break }
                    continue
                }
                if let s = String(data: data, encoding: .utf8) {
                    self.lock.lock()
                    self.buffer += s
                    self.lock.unlock()
                }
            }
        }.start()
        send("uci")
        waitFor("uciok", timeout: 8)
        send("setoption name Threads value 2")
        send("setoption name Hash value 128")
        send("setoption name UCI_LimitStrength value true")
        send("isready")
        waitFor("readyok", timeout: 8)
    }

    func send(_ s: String) {
        guard let d = (s + "\n").data(using: .utf8) else { return }
        try? input.fileHandleForWriting.write(contentsOf: d)
    }

    /// Legge una riga; se il buffer resta vuoto a lungo, restituisce nil.
    func readLine(timeout: TimeInterval) -> String? {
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

    func waitFor(_ token: String, timeout: TimeInterval) {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            guard let line = readLine(timeout: max(0.1, deadline.timeIntervalSinceNow)) else { return }
            if line.contains(token) { return }
        }
    }

    func setElo(_ elo: Int) {
        send("setoption name UCI_Elo value \(elo)")
    }

    /// Imposta la forza per un Elo arbitrario (>= 700).
    /// UCI_Elo di Stockfish parte da 1320: sotto quella soglia usiamo UCI_Elo=1320
    /// + Skill Level proporzionale (0=debolissimo) + UCI_LimitStrength.
    func setStrength(elo: Int) {
        if elo >= 1320 {
            send("setoption name UCI_Elo value \(elo)")
            send("setoption name Skill Level value 20")
        } else {
            send("setoption name UCI_Elo value 1320")
            let skill = max(0, min(20, Int(round(20.0 * Double(elo - 700) / 620.0))))
            send("setoption name Skill Level value \(skill)")
        }
        send("setoption name UCI_LimitStrength value true")
    }

    /// Svuota il buffer di output (righe residue di ricerche precedenti).
    private func drain() {
        lock.lock()
        buffer = ""
        lock.unlock()
    }

    /// Invia comandi e attende 'readyok' dove previsto, svuotando le righe residue fra un comando e l'altro.
    private func sync(_ commands: [String], readyTimeout: TimeInterval = 5) {
        for c in commands {
            drain()
            send(c)
            if c == "isready" {
                waitFor("readyok", timeout: readyTimeout)
            }
        }
        drain()
    }

    /// Restituisce la mossa in UCI, oppure nil in caso di timeout.
    func bestMove(fen: String, movetimeMs: Int = 400) -> String? {
        // drena eventuali righe residue (bestmove vecbestmove, info, ecc.)
        lock.lock()
        buffer = ""
        lock.unlock()
        send("ucinewgame")
        send("position fen \(fen)")
        send("go movetime \(movetimeMs)")
        let deadline = Date().addingTimeInterval(TimeInterval(movetimeMs) / 1000 + 20)
        var lastInfo = ""
        while Date() < deadline {
            guard let line = readLine(timeout: max(0.1, deadline.timeIntervalSinceNow)) else { continue }
            if line.hasPrefix("info") { lastInfo = line }
            if line.hasPrefix("bestmove") {
                let parts = line.split(separator: " ")
                if parts.count > 1, parts[1] != "(none)" { return String(parts[1]) }
                return nil
            }
        }
        print("TIMEOUT bestMove. ultima info: \(lastInfo)")
        return nil
    }

    func quit() {
        send("quit")
        if let p = proc { p.terminate() }
    }
}
