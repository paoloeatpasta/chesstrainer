import Foundation

// Verifica l'invariante chiave dell'animazione: dopo una CATTURA la logica di
// applyMoveAnimated deve preservare l'ID stabile del pezzo che si muove.
// (Il modello è lo stesso di App.swift: qui testiamo la sequenza d4xd5.)
import Foundation

@main
struct CaptureAnimTest {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        var b = Board.initial()
        // pieceIds: sq -> id stabile (come in GameModel)
        var pieceIds: [Int: Int] = [:]
        var nextId = 1
        func rebuild() {
            var ids: [Int: Int] = [:]
            for sq in 0..<64 where b.sq[sq] != 0 {
                let id = pieceIds[sq] ?? nextId
                if pieceIds[sq] == nil { nextId += 1 }
                ids[sq] = id
            }
            pieceIds = ids
        }
        rebuild()
        func applyAnimated(_ m: Move) {
            let from = m.from, to = m.to
            let movingId = pieceIds[from]
            var capturedSq: Int? = b.sq[to] != 0 ? to : nil
            if capturedSq == nil, typeOf(b.sq[from]) == 1, to == b.ep, from % 8 != to % 8 {
                capturedSq = to + (b.turn == WHITE ? -8 : 8)
            }
            b.apply(m)
            if let c = capturedSq, c != to { pieceIds[c] = nil }   // non sovrascrivere l'arrivo
            if let id = movingId { pieceIds[to] = id }
            pieceIds[from] = nil
            rebuild()
        }
        // 1.e4 c5 2.d4 Nf6 3.e5 Nd5 4.Nxd5?? no. Cattura semplice: 1.e4 d5 2.exd5
        let seq = ["e2e4", "d7d5", "e4d5"]
        var idOfD4Pawn: Int? = nil
        for (i, u) in seq.enumerated() {
            guard let mv = Move(uci: u), b.legalMoves().contains(mv) else { print("ILLEGALE \(u)"); exit(1) }
            if u == "e2e4" { idOfD4Pawn = pieceIds[mv.from] }
            let wasCapture = b.sq[mv.to] != 0
            applyAnimated(mv)
            if u == "e4d5" {
                print("e4xd5 cattura=\(wasCapture) (atteso true)")
                let idOnD5 = pieceIds[35]
                print("ID su d5 dopo cattura: \(String(describing: idOnD5)), ID pedone prima: \(String(describing: idOfD4Pawn))")
                guard wasCapture, idOnD5 == idOfD4Pawn else {
                    print("FAIL: l'ID stabile non è preservato sulla casella di cattura → niente animazione")
                    exit(1)
                }
                print("OK: ID stabile preservato su d5 → SwiftUI animerà lo scivolamento e4→d5")
            }
        }
        print("CAPTURE ANIM TEST OK")
    }
}
