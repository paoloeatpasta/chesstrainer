import Foundation

// Verifica che tutte le 9 lingue abbiano tutte le chiavi UI e che i nomi
// delle aperture coprano tutti gli id di Openings.all in ogni lingua.
@main
struct L10nTest {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        let keys = ["eloOpponent","elo","openingDefense","searchPh","opening","newGame","hint",
                    "training","freeGame","playsCol","white","black","captured","byWhite","byBlack",
                    "moves","back","forward","returnGame","turn","youPlay","review","moveOne","moveMany",
                    "engineNoReply","mateWin","mateLose","stalemate","fifty","matWhite","matBlack","even","language"]
        var fail = 0
        for lang in AppLanguage.allCases {
            for k in keys {
                let v = lang.t(k)
                if v == k { print("MANCA chiave \(k) in \(lang.rawValue)"); fail += 1 }
                if v.contains("\\u{") { print("ESCAPE non risolto in \(lang.rawValue)/\(k): \(v)"); fail += 1 }
            }
        }
        // ogni apertura deve avere traduzione in ogni lingua
        for o in Openings.all {
            for lang in AppLanguage.allCases {
                let n = OpeningsLocalized.localized[o.id]?[lang.rawValue]
                if n == nil { print("MANCA nome \(o.id) in \(lang.rawValue)"); fail += 1 }
                else if n!.contains("\\u{") || n!.isEmpty { print("Nome corrotto \(o.id)/\(lang.rawValue): \(n!)"); fail += 1 }
            }
        }
        // default = inglese
        let l = L10n()
        if l.lang != .en { print("default errato: \(l.lang)"); fail += 1 }
        print(l.t("newGame"), "|", l.t("captured"), "|", AppLanguage.ru.flag, AppLanguage.ar.flag, AppLanguage.hi.nativeName)
        if fail > 0 { print("L10N TEST FALLITO: \(fail) errori"); exit(1) }
        print("L10N TEST OK — 9 lingue x \(keys.count) chiavi + \(Openings.all.count) aperture complete")
    }
}
