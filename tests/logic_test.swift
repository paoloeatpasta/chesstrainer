import Foundation

@main
struct LogicTest {
    static func main() {
    // Test headless della logica Board: perft dalla posizione iniziale e da Kiwipete.
    func perft(_ b: Board, _ depth: Int) -> Int {
    if depth == 0 { return 1 }
    var nodes = 0
    for m in b.legalMoves() {
        let c = b.clone()
        c.apply(m)
        nodes += perft(c, depth - 1)
    }
    return nodes
}

let start = Board.initial()
print("FEN iniziale: \(start.fen())")
let p1 = perft(start, 1)
let p2 = perft(start, 2)
let p3 = perft(start, 3)
let p4 = perft(start, 4)
print("perft(1)=\(p1) (atteso 20)")
print("perft(2)=\(p2) (atteso 400)")
print("perft(3)=\(p3) (atteso 8902)")
print("perft(4)=\(p4) (atteso 197281)")
if !(p1 == 20 && p2 == 400 && p3 == 8902 && p4 == 197281) { fatalError("PERFT START FALLITO") }

let kiwi = Board(fen: "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1")!
print("FEN kiwipete: \(kiwi.fen())")
let k1 = perft(kiwi, 1)
let k2 = perft(kiwi, 2)
let k3 = perft(kiwi, 3)
print("kiwi perft(1)=\(k1) (48)  perft(2)=\(k2) (2039)  perft(3)=\(k3) (97862)")
if !(k1 == 48 && k2 == 2039 && k3 == 97862) { fatalError("PERFT KIWIPETE FALLITO") }

// Test FEN round-trip
if start.fen() != "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1" { fatalError("FEN iniziale errato") }

// Test scacco matto del barbiere (fool's mate)
let f = Board.initial()
for u in ["f2f3", "e7e5", "g2g4", "d8h4"] {
    let ok = f.makeUCI(u)
    print("mossa \(u) applicata: \(ok)")
    if !ok { fatalError("mossa illegale in fool's mate: \(u)") }
}
print("Fool's mate result: \(f.result())")
if f.result() != .checkmate(winner: BLACK) { fatalError("fool's mate non rilevato") }

// Test SAN
let s = Board.initial()
let m = Move(uci: "e2e4")!
print("SAN e2e4 = \(s.san(for: m)) (atteso e4)")
if s.san(for: m) != "e4" { fatalError("SAN errato") }
_ = s.makeUCI("e2e4")
let m2 = Move(uci: "g8f6")!
print("SAN g8f6 = \(s.san(for: m2)) (atteso Nf6)")
if s.san(for: m2) != "Nf6" { fatalError("SAN errato") }

// Test arrocco: posizione con arrocco disponibile
let cast = Board(fen: "r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1")!
let legal = cast.legalMoves().map { $0.uci }
print("Arrocco dispo: O-O=\(legal.contains("e1g1")) O-O-O=\(legal.contains("e1c1"))")
if !(legal.contains("e1g1") && legal.contains("e1c1")) { fatalError("arrocco mancante") }
_ = cast.makeUCI("e1g1")
print("Dopo O-O FEN: \(cast.fen())")
if !cast.fen().hasPrefix("r3k2r/8/8/8/8/8/8/R4RK1 b kq - 1 1") { fatalError("arrocco FEN errato") }

print("TUTTI I TEST SUPERATI")
    }
}
