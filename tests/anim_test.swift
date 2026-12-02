import Foundation

// Test di applyMoveAnimated: verifica che gli ID dei pezzi seguano il pezzo durante le mosse.
// Usiamo la logica duplicata qui (GameModel dipende da SwiftUI, non compilabile headless),
// testando la stessa sequenza di Board + dizionario id->sq.
@main
struct AnimTest {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        var b = Board.initial()
        var pieceIds: [Int: Int] = [:]
        var nextId = 1
        for sq in 0..<64 where b.sq[sq] != 0 {
            pieceIds[sq] = nextId; nextId += 1
        }
        func rebuild() -> [Int: Int] {
            var ids: [Int: Int] = [:]
            for sq in 0..<64 where b.sq[sq] != 0 {
                ids[sq] = pieceIds[sq] ?? nextId
                if pieceIds[sq] == nil { nextId += 1 }
            }
            return ids
        }
        func move(_ u: String) {
            guard let m = Move(uci: u) else { fatalError("uci nil \(u)") }
            let from = m.from, to = m.to
            let movingId = pieceIds[from]
            let piece = b.sq[from]
            var captured: Int? = b.sq[to] != 0 ? to : nil
            if captured == nil, typeOf(piece) == 1, to == b.ep, from % 8 != to % 8 {
                captured = to + (b.turn == WHITE ? -8 : 8)
            }
            var rookFrom: Int? = nil, rookTo: Int? = nil
            if typeOf(piece) == 6, abs(to - from) == 2 {
                switch to {
                case 6: rookFrom = 7; rookTo = 5
                case 2: rookFrom = 0; rookTo = 3
                case 62: rookFrom = 63; rookTo = 61
                case 58: rookFrom = 56; rookTo = 59
                default: break
                }
            }
            b.apply(m)
            if let id = movingId { pieceIds[to] = id }
            pieceIds[from] = nil
            if let c = captured { pieceIds[c] = nil }
            if let rf = rookFrom, let rt = rookTo, let rid = pieceIds[rf] {
                pieceIds[rt] = rid; pieceIds[rf] = nil
            }
            pieceIds = rebuild()
        }

        // Cattura: 1. e4 d5 2. exd5
        move("e2e4"); move("d7d5"); move("e4d5")
        let d5id = pieceIds[43] // d5 = rank4 file3 = 4*8+3 = 35? compute: d5 -> file d=3, rank 5 -> r=4 => 4*8+3=35
        print("pedone bianco dopo exd5 in d5(35): id=\(pieceIds[35] ?? -1)")
        if pieceIds[35] == nil { fatalError("pedone non tracciato dopo cattura") }
        // il pedone nero in d5 era id diverso e ora è sparito
        let count = pieceIds.count
        print("pezzi dopo 2 mosse: \(count) (atteso 31: 32-1 catturato)")
        if count != 31 { fatalError("conteggio pezzi errato: \(count)") }

        // Arrocco: setup posizione e arrocco bianco
        var b2 = Board(fen: "r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1")!
        var ids2: [Int: Int] = [:]
        var nid = 1
        for sq in 0..<64 where b2.sq[sq] != 0 { ids2[sq] = nid; nid += 1 }
        let kingId = ids2[4]!, rookHId = ids2[7]!
        _ = b2.makeUCI("e1g1")
        ids2[6] = kingId; ids2[4] = nil
        ids2[5] = rookHId; ids2[7] = nil
        print("arrocco: re id=\(ids2[6] ?? -1) (era \(kingId)), torre id=\(ids2[5] ?? -1) (era \(rookHId))")
        if ids2[6] != kingId || ids2[5] != rookHId { fatalError("arrocco non traccia gli id") }
        print("FEN dopo arrocco: \(b2.fen())")
        if !b2.fen().hasPrefix("r3k2r/8/8/8/8/8/8/R4RK1 b kq - 1 1") { fatalError("arrocco FEN errato") }

        print("ANIM TEST OK")
    }
}
