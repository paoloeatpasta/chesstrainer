import Foundation

let WHITE = 0
let BLACK = 8

func typeOf(_ p: Int) -> Int { p & 7 }
func colorOf(_ p: Int) -> Int { p & 8 }
func makePiece(_ t: Int, _ c: Int) -> Int { t | c }

func sqName(_ i: Int) -> String {
    String(Character(UnicodeScalar(97 + i % 8)!)) + String(1 + i / 8)
}
func nameToSq(_ s: String) -> Int {
    let bytes = Array(s.utf8)
    let f = Int(bytes[0] - 97)
    let r = Int(bytes[1] - 49)
    return r * 8 + f
}

struct Move: Equatable, Hashable {
    let from: Int
    let to: Int
    let promo: Int // 0 = none, else piece type 2..5
    init(_ from: Int, _ to: Int, _ promo: Int = 0) {
        self.from = from; self.to = to; self.promo = promo
    }
    var uci: String {
        var s = sqName(from) + sqName(to)
        switch promo {
        case 5: s += "q"
        case 4: s += "r"
        case 3: s += "b"
        case 2: s += "n"
        default: break
        }
        return s
    }
    init?(uci: String) {
        let b = Array(uci.utf8)
        guard b.count >= 4 else { return nil }
        let f = (Int(b[1]) - 49) * 8 + (Int(b[0]) - 97)
        let t = (Int(b[3]) - 49) * 8 + (Int(b[2]) - 97)
        guard f >= 0, f < 64, t >= 0, t < 64 else { return nil }
        var p = 0
        if b.count >= 5 {
            switch Character(UnicodeScalar(b[4])) {
            case "q": p = 5
            case "r": p = 4
            case "b": p = 3
            case "n": p = 2
            default: return nil
            }
        }
        self.init(f, t, p)
    }
}

enum GameResult: Equatable {
    case ongoing, check, checkmate(winner: Int), stalemate, fiftyMoveDraw
}

class Board {
    var sq = [Int](repeating: 0, count: 64)
    var turn = WHITE
    var castling = "KQkq"
    var ep = -1
    var halfmove = 0
    var fullmove = 1

    static func initial() -> Board {
        let b = Board()
        b.setupInitial()
        return b
    }

    init() {}

    init?(fen: String) {
        let parts = fen.split(separator: " ").map(String.init)
        guard parts.count >= 4 else { return nil }
        let rows = parts[0].split(separator: "/").map(String.init)
        guard rows.count == 8 else { return nil }
        for (ri, row) in rows.enumerated() {
            let rank = 7 - ri
            var file = 0
            for ch in row {
                if let d = ch.wholeNumberValue, d > 0 {
                    file += d
                } else {
                    let c: Int = "pnbrqk".contains(ch.lowercased()) && ch.isUppercase ? WHITE : BLACK
                    let t: Int
                    switch ch.lowercased() {
                    case "p": t = 1; case "n": t = 2; case "b": t = 3
                    case "r": t = 4; case "q": t = 5; case "k": t = 6
                    default: return nil
                    }
                    guard file < 8 else { return nil }
                    sq[rank * 8 + file] = makePiece(t, c)
                    file += 1
                }
            }
            guard file == 8 else { return nil }
        }
        turn = parts[1] == "b" ? BLACK : WHITE
        castling = parts[2] == "-" ? "" : parts[2]
        ep = parts[3] == "-" ? -1 : nameToSq(parts[3])
        if parts.count > 4 { halfmove = Int(parts[4]) ?? 0 }
        if parts.count > 5 { fullmove = Int(parts[5]) ?? 1 }
    }

    func setupInitial() {
        sq = [Int](repeating: 0, count: 64)
        let back = [4, 2, 3, 5, 6, 3, 2, 4]
        for f in 0..<8 {
            sq[f] = makePiece(back[f], WHITE)
            sq[8 + f] = makePiece(1, WHITE)
            sq[48 + f] = makePiece(1, BLACK)
            sq[56 + f] = makePiece(back[f], BLACK)
        }
        turn = WHITE
        castling = "KQkq"
        ep = -1
        halfmove = 0
        fullmove = 1
    }

    func clone() -> Board {
        let b = Board()
        b.sq = sq
        b.turn = turn
        b.castling = castling
        b.ep = ep
        b.halfmove = halfmove
        b.fullmove = fullmove
        return b
    }

    func kingSq(_ c: Int) -> Int {
        for i in 0..<64 where sq[i] == makePiece(6, c) { return i }
        return -1
    }

    func isAttacked(_ s: Int, by: Int) -> Bool {
        let f = s % 8, r = s / 8
        if by == WHITE {
            if r > 0 {
                if f > 0 && sq[s - 9] == makePiece(1, WHITE) { return true }
                if f < 7 && sq[s - 7] == makePiece(1, WHITE) { return true }
            }
        } else {
            if r < 7 {
                if f > 0 && sq[s + 7] == makePiece(1, BLACK) { return true }
                if f < 7 && sq[s + 9] == makePiece(1, BLACK) { return true }
            }
        }
        let knightJumps = [(-2, -1), (-2, 1), (-1, -2), (-1, 2), (1, -2), (1, 2), (2, -1), (2, 1)]
        for (df, dr) in knightJumps {
            let nf = f + df, nr = r + dr
            if nf >= 0, nf < 8, nr >= 0, nr < 8, sq[nr * 8 + nf] == makePiece(2, by) { return true }
        }
        for df in -1...1 {
            for dr in -1...1 {
                if df == 0 && dr == 0 { continue }
                let nf = f + df, nr = r + dr
                if nf >= 0, nf < 8, nr >= 0, nr < 8, sq[nr * 8 + nf] == makePiece(6, by) { return true }
            }
        }
        let diag = [(-1, -1), (1, -1), (-1, 1), (1, 1)]
        for (df, dr) in diag {
            var nf = f + df, nr = r + dr
            while nf >= 0, nf < 8, nr >= 0, nr < 8 {
                let p = sq[nr * 8 + nf]
                if p != 0 {
                    if colorOf(p) == by, typeOf(p) == 3 || typeOf(p) == 5 { return true }
                    break
                }
                nf += df; nr += dr
            }
        }
        let orth = [(-1, 0), (1, 0), (0, -1), (0, 1)]
        for (df, dr) in orth {
            var nf = f + df, nr = r + dr
            while nf >= 0, nf < 8, nr >= 0, nr < 8 {
                let p = sq[nr * 8 + nf]
                if p != 0 {
                    if colorOf(p) == by, typeOf(p) == 4 || typeOf(p) == 5 { return true }
                    break
                }
                nf += df; nr += dr
            }
        }
        return false
    }

    func inCheck(_ c: Int) -> Bool {
        isAttacked(kingSq(c), by: c ^ 8)
    }

    func pseudoMoves() -> [Move] {
        var moves: [Move] = []
        let c = turn
        for i in 0..<64 {
            let p = sq[i]
            guard p != 0, colorOf(p) == c else { continue }
            let t = typeOf(p), f = i % 8, r = i / 8
            switch t {
            case 1:
                let dir = c == WHITE ? 1 : -1
                let startRank = c == WHITE ? 1 : 6
                let promoRank = c == WHITE ? 7 : 0
                let one = i + dir * 8
                if one >= 0, one < 64, sq[one] == 0 {
                    if one / 8 == promoRank {
                        for pr in [5, 4, 3, 2] { moves.append(Move(i, one, pr)) }
                    } else {
                        moves.append(Move(i, one))
                    }
                    let two = i + dir * 16
                    if r == startRank, two >= 0, two < 64, sq[two] == 0 {
                        moves.append(Move(i, two))
                    }
                }
                for df in [-1, 1] {
                    let nf = f + df
                    guard nf >= 0, nf < 8 else { continue }
                    let j = i + dir * 8 + df
                    guard j >= 0, j < 64 else { continue }
                    if sq[j] != 0, colorOf(sq[j]) != c {
                        if j / 8 == promoRank {
                            for pr in [5, 4, 3, 2] { moves.append(Move(i, j, pr)) }
                        } else {
                            moves.append(Move(i, j))
                        }
                    } else if sq[j] == 0, j == ep {
                        moves.append(Move(i, j))
                    }
                }
            case 2:
                let jumps = [(-2, -1), (-2, 1), (-1, -2), (-1, 2), (1, -2), (1, 2), (2, -1), (2, 1)]
                for (df, dr) in jumps {
                    let nf = f + df, nr = r + dr
                    if nf >= 0, nf < 8, nr >= 0, nr < 8 {
                        let j = nr * 8 + nf
                        if sq[j] == 0 || colorOf(sq[j]) != c { moves.append(Move(i, j)) }
                    }
                }
            case 3, 4, 5:
                let dirs: [(Int, Int)]
                if t == 3 { dirs = [(-1, -1), (1, -1), (-1, 1), (1, 1)] }
                else if t == 4 { dirs = [(-1, 0), (1, 0), (0, -1), (0, 1)] }
                else { dirs = [(-1, -1), (1, -1), (-1, 1), (1, 1), (-1, 0), (1, 0), (0, -1), (0, 1)] }
                for (df, dr) in dirs {
                    var nf = f + df, nr = r + dr
                    while nf >= 0, nf < 8, nr >= 0, nr < 8 {
                        let j = nr * 8 + nf
                        if sq[j] == 0 {
                            moves.append(Move(i, j))
                        } else {
                            if colorOf(sq[j]) != c { moves.append(Move(i, j)) }
                            break
                        }
                        nf += df; nr += dr
                    }
                }
            case 6:
                for df in -1...1 {
                    for dr in -1...1 {
                        if df == 0 && dr == 0 { continue }
                        let nf = f + df, nr = r + dr
                        if nf >= 0, nf < 8, nr >= 0, nr < 8 {
                            let j = nr * 8 + nf
                            if sq[j] == 0 || colorOf(sq[j]) != c { moves.append(Move(i, j)) }
                        }
                    }
                }
                let enemy = c ^ 8
                if c == WHITE, i == 4 {
                    if castling.contains("K"), sq[5] == 0, sq[6] == 0, sq[7] == makePiece(4, WHITE),
                       !isAttacked(4, by: enemy), !isAttacked(5, by: enemy), !isAttacked(6, by: enemy) {
                        moves.append(Move(4, 6))
                    }
                    if castling.contains("Q"), sq[1] == 0, sq[2] == 0, sq[3] == 0, sq[0] == makePiece(4, WHITE),
                       !isAttacked(4, by: enemy), !isAttacked(3, by: enemy), !isAttacked(2, by: enemy) {
                        moves.append(Move(4, 2))
                    }
                }
                if c == BLACK, i == 60 {
                    if castling.contains("k"), sq[61] == 0, sq[62] == 0, sq[63] == makePiece(4, BLACK),
                       !isAttacked(60, by: enemy), !isAttacked(61, by: enemy), !isAttacked(62, by: enemy) {
                        moves.append(Move(60, 62))
                    }
                    if castling.contains("q"), sq[57] == 0, sq[58] == 0, sq[59] == 0, sq[56] == makePiece(4, BLACK),
                       !isAttacked(60, by: enemy), !isAttacked(59, by: enemy), !isAttacked(58, by: enemy) {
                        moves.append(Move(60, 58))
                    }
                }
            default:
                break
            }
        }
        return moves
    }

    func legalMoves() -> [Move] {
        var res: [Move] = []
        let c = turn
        for m in pseudoMoves() {
            let b = clone()
            b.apply(m)
            if !b.inCheck(c) { res.append(m) }
        }
        return res
    }

    func apply(_ m: Move) {
        let p = sq[m.from]
        let c = colorOf(p)
        let isPawn = typeOf(p) == 1
        let isEnPassant = isPawn && m.to == ep && m.from % 8 != m.to % 8 && sq[m.to] == 0
        let captured = isEnPassant ? makePiece(1, c ^ 8) : sq[m.to]

        if isEnPassant {
            sq[m.to + (c == WHITE ? -8 : 8)] = 0
        }
        sq[m.to] = m.promo != 0 ? makePiece(m.promo, c) : p
        sq[m.from] = 0

        if typeOf(p) == 6 {
            if m.from == 4, m.to == 6 { sq[5] = sq[7]; sq[7] = 0 }
            if m.from == 4, m.to == 2 { sq[3] = sq[0]; sq[0] = 0 }
            if m.from == 60, m.to == 62 { sq[61] = sq[63]; sq[63] = 0 }
            if m.from == 60, m.to == 58 { sq[59] = sq[56]; sq[56] = 0 }
        }

        var cr = castling
        if p == makePiece(6, WHITE) { cr = cr.replacingOccurrences(of: "K", with: "").replacingOccurrences(of: "Q", with: "") }
        if p == makePiece(6, BLACK) { cr = cr.replacingOccurrences(of: "k", with: "").replacingOccurrences(of: "q", with: "") }
        if m.from == 7 || m.to == 7 { cr = cr.replacingOccurrences(of: "K", with: "") }
        if m.from == 0 || m.to == 0 { cr = cr.replacingOccurrences(of: "Q", with: "") }
        if m.from == 63 || m.to == 63 { cr = cr.replacingOccurrences(of: "k", with: "") }
        if m.from == 56 || m.to == 56 { cr = cr.replacingOccurrences(of: "q", with: "") }
        castling = cr

        ep = (isPawn && abs(m.to - m.from) == 16) ? (m.from + m.to) / 2 : -1
        halfmove = (isPawn || captured != 0) ? 0 : halfmove + 1
        if c == BLACK { fullmove += 1 }
        turn ^= 8
    }

    func makeUCI(_ uci: String) -> Bool {
        guard let m = Move(uci: uci), legalMoves().contains(m) else { return false }
        apply(m)
        return true
    }

    func result() -> GameResult {
        let moves = legalMoves()
        if moves.isEmpty {
            if inCheck(turn) { return .checkmate(winner: turn ^ 8) }
            return .stalemate
        }
        if halfmove >= 100 { return .fiftyMoveDraw }
        if inCheck(turn) { return .check }
        return .ongoing
    }

    func fen() -> String {
        var rows: [String] = []
        for r in (0..<8).reversed() {
            var row = ""
            var empty = 0
            for f in 0..<8 {
                let p = sq[r * 8 + f]
                if p == 0 {
                    empty += 1
                } else {
                    if empty > 0 { row += String(empty); empty = 0 }
                    var ch = ["", "P", "N", "B", "R", "Q", "K"][typeOf(p)]
                    if colorOf(p) == BLACK { ch = ch.lowercased() }
                    row += ch
                }
            }
            if empty > 0 { row += String(empty) }
            rows.append(row)
        }
        let t = turn == WHITE ? "w" : "b"
        let c = castling.isEmpty ? "-" : castling
        let e = ep >= 0 ? sqName(ep) : "-"
        return rows.joined(separator: "/") + " \(t) \(c) \(e) \(halfmove) \(fullmove)"
    }

    func san(for m: Move) -> String {
        var s = ""
        let p = sq[m.from]
        let t = typeOf(p)
        let isCap = sq[m.to] != 0 || (t == 1 && m.to == ep && m.from % 8 != m.to % 8)
        if t == 6 {
            if (m.from == 4 && m.to == 6) || (m.from == 60 && m.to == 62) { s = "O-O" }
            else if (m.from == 4 && m.to == 2) || (m.from == 60 && m.to == 58) { s = "O-O-O" }
            else { s = "K" + (isCap ? "x" : "") + sqName(m.to) }
        } else if t == 1 {
            if isCap { s = String(Character(UnicodeScalar(97 + m.from % 8)!)) + "x" }
            s += sqName(m.to)
            if m.promo != 0 { s += "=" + ["", "", "N", "B", "R", "Q"][m.promo] }
        } else {
            s = ["", "", "N", "B", "R", "Q", "K"][t]
            let others = legalMoves().filter { $0.to == m.to && $0.from != m.from && typeOf(sq[$0.from]) == t }
            if !others.isEmpty {
                let sameFile = others.contains { $0.from % 8 == m.from % 8 }
                let sameRank = others.contains { $0.from / 8 == m.from / 8 }
                if !sameFile {
                    s += String(Character(UnicodeScalar(97 + m.from % 8)!))
                } else if !sameRank {
                    s += String(1 + m.from / 8)
                } else {
                    s += sqName(m.from)
                }
            }
            if isCap { s += "x" }
            s += sqName(m.to)
        }
        let b = clone()
        b.apply(m)
        if b.inCheck(b.turn) { s += b.legalMoves().isEmpty ? "#" : "+" }
        return s
    }
}
