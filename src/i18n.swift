import Foundation
import SwiftUI

// Localizzazione runtime: 9 lingue, default inglese, selettore a bandierine.
// La lingua scelta e' salvata in UserDefaults.

enum AppLanguage: String, CaseIterable, Identifiable {
    case en, it, es, fr, pt, ru, zh, ar, hi
    var id: String { rawValue }

    var flag: String {
        switch self {
        case .en: return "🇬🇧"
        case .it: return "🇮🇹"
        case .es: return "🇪🇸"
        case .fr: return "🇫🇷"
        case .pt: return "🇵🇹"
        case .ru: return "🇷🇺"
        case .zh: return "🇨🇳"
        case .ar: return "🇸🇦"
        case .hi: return "🇮🇳"
        }
    }

    var nativeName: String {
        switch self {
        case .en: return "English"
        case .it: return "Italiano"
        case .es: return "Español"
        case .fr: return "Français"
        case .pt: return "Português"
        case .ru: return "Русский"
        case .zh: return "中文"
        case .ar: return "العربية"
        case .hi: return "हिन्दी"
        }
    }

    func t(_ key: String) -> String { ui[key] ?? key }
    func f(_ key: String, _ args: CVarArg...) -> String {
        String(format: t(key), arguments: args)
    }

    private var ui: [String: String] {
        switch self {
        case .en: return L10nEN.s
        case .it: return L10nIT.s
        case .es: return L10nES.s
        case .fr: return L10nFR.s
        case .pt: return L10nPT.s
        case .ru: return L10nRU.s
        case .zh: return L10nZH.s
        case .ar: return L10nAR.s
        case .hi: return L10nHI.s
        }
    }
}

enum L10nEN { static let s: [String: String] = [
    "eloOpponent": "Opponent Elo (engine)", "elo": "Elo",
    "openingDefense": "Opening / Defence", "searchPh": "Search opening or defence…",
    "opening": "Opening", "newGame": "New game",
    "hint": "Choose Elo and opening, then press \"New game\".",
    "training": "Training: %@ — you play %@.",
    "freeGame": "Free play — you play %@.",
    "playsCol": "you play %@",
    "white": "White", "black": "Black",
    "captured": "Captured pieces", "byWhite": "By White:", "byBlack": "By Black:",
    "moves": "Moves", "back": "Back", "forward": "Forward", "returnGame": "Back to game",
    "turn": "To move: %@", "youPlay": "You play: %@",
    "review": "Review: position after %d %@ of %d — read-only",
    "moveOne": "move", "moveMany": "moves",
    "engineNoReply": "The engine did not respond.",
    "mateWin": "Checkmate — you won!", "mateLose": "Checkmate — you lost.",
    "stalemate": "Stalemate — draw.", "fifty": "Draw by the 50-move rule.",
    "matWhite": "White +%d", "matBlack": "Black +%d", "even": "Even",
    "language": "Language",
]}

enum L10nIT { static let s: [String: String] = [
    "eloOpponent": "Elo avversario (motore)", "elo": "Elo",
    "openingDefense": "Apertura / Difesa", "searchPh": "Cerca apertura o difesa…",
    "opening": "Apertura", "newGame": "Nuova partita",
    "hint": "Scegli Elo e apertura, poi premi «Nuova partita».",
    "training": "Allenamento: %@ — giochi col %@.",
    "freeGame": "Partita libera — giochi col %@.",
    "playsCol": "giochi col %@",
    "white": "Bianco", "black": "Nero",
    "captured": "Pezzi catturati", "byWhite": "Dal Bianco:", "byBlack": "Dal Nero:",
    "moves": "Mosse", "back": "Indietro", "forward": "Avanti", "returnGame": "Torna alla partita",
    "turn": "Muove: %@", "youPlay": "Tu giochi: %@",
    "review": "Revisione: posizione dopo %d %@ su %d — sola lettura",
    "moveOne": "mossa", "moveMany": "mosse",
    "engineNoReply": "Il motore non ha risposto.",
    "mateWin": "Scacco matto — hai vinto!", "mateLose": "Scacco matto — hai perso.",
    "stalemate": "Stallo — patta.", "fifty": "Patta per regola delle 50 mosse.",
    "matWhite": "Bianco +%d", "matBlack": "Nero +%d", "even": "Pari",
    "language": "Lingua",
]}

enum L10nES { static let s: [String: String] = [
    "eloOpponent": "Elo del rival (motor)", "elo": "Elo",
    "openingDefense": "Apertura / Defensa", "searchPh": "Buscar apertura o defensa…",
    "opening": "Apertura", "newGame": "Nueva partida",
    "hint": "Elige Elo y apertura y pulsa «Nueva partida».",
    "training": "Entrenamiento: %@ — juegas con %@.",
    "freeGame": "Partida libre — juegas con %@.",
    "playsCol": "juegas con %@",
    "white": "Blancas", "black": "Negras",
    "captured": "Piezas capturadas", "byWhite": "Por las blancas:", "byBlack": "Por las negras:",
    "moves": "Jugadas", "back": "Atrás", "forward": "Adelante", "returnGame": "Volver a la partida",
    "turn": "Mueven: %@", "youPlay": "Juegas: %@",
    "review": "Revisión: posición tras %d %@ de %d — solo lectura",
    "moveOne": "jugada", "moveMany": "jugadas",
    "engineNoReply": "El motor no respondió.",
    "mateWin": "¡Jaque mate — has ganado!", "mateLose": "Jaque mate — has perdido.",
    "stalemate": "Tablas por ahogado.", "fifty": "Tablas por regla de 50 jugadas.",
    "matWhite": "Blancas +%d", "matBlack": "Negras +%d", "even": "Igual",
    "language": "Idioma",
]}

enum L10nFR { static let s: [String: String] = [
    "eloOpponent": "Elo de l'adversaire (moteur)", "elo": "Elo",
    "openingDefense": "Ouverture / Défense", "searchPh": "Rechercher ouverture ou défense…",
    "opening": "Ouverture", "newGame": "Nouvelle partie",
    "hint": "Choisis l'Elo et l'ouverture, puis appuie sur «Nouvelle partie».",
    "training": "Entraînement : %@ — tu joues les %@.",
    "freeGame": "Partie libre — tu joues les %@.",
    "playsCol": "tu joues les %@",
    "white": "Blancs", "black": "Noirs",
    "captured": "Pièces capturées", "byWhite": "Par les Blancs :", "byBlack": "Par les Noirs :",
    "moves": "Coups", "back": "Retour", "forward": "Avant", "returnGame": "Retour à la partie",
    "turn": "Au trait : %@", "youPlay": "Tu joues : %@",
    "review": "Revue : position après %d %@ sur %d — lecture seule",
    "moveOne": "coup", "moveMany": "coups",
    "engineNoReply": "Le moteur n'a pas répondu.",
    "mateWin": "Échec et mat — tu as gagné !", "mateLose": "Échec et mat — tu as perdu.",
    "stalemate": "Pat — partie nulle.", "fifty": "Nulle par la règle des 50 coups.",
    "matWhite": "Blancs +%d", "matBlack": "Noirs +%d", "even": "Égalité",
    "language": "Langue",
]}

enum L10nPT { static let s: [String: String] = [
    "eloOpponent": "Elo do adversário (motor)", "elo": "Elo",
    "openingDefense": "Abertura / Defesa", "searchPh": "Procurar abertura ou defesa…",
    "opening": "Abertura", "newGame": "Nova partida",
    "hint": "Escolha o Elo e a abertura e prima «Nova partida».",
    "training": "Treino: %@ — você joga com as %@.",
    "freeGame": "Jogo livre — você joga com as %@.",
    "playsCol": "você joga com as %@",
    "white": "Brancas", "black": "Pretas",
    "captured": "Peças capturadas", "byWhite": "Pelas brancas:", "byBlack": "Pelas pretas:",
    "moves": "Jogadas", "back": "Voltar", "forward": "Avançar", "returnGame": "Voltar ao jogo",
    "turn": "A jogar: %@", "youPlay": "Você joga: %@",
    "review": "Revisão: posição após %d %@ de %d — somente leitura",
    "moveOne": "jogada", "moveMany": "jogadas",
    "engineNoReply": "O motor não respondeu.",
    "mateWin": "Xeque-mate — você venceu!", "mateLose": "Xeque-mate — você perdeu.",
    "stalemate": "Afogamento — empate.", "fifty": "Empate pela regra das 50 jogadas.",
    "matWhite": "Brancas +%d", "matBlack": "Pretas +%d", "even": "Igual",
    "language": "Idioma",
]}

enum L10nRU { static let s: [String: String] = [
    "eloOpponent": "Эло соперника (движок)", "elo": "Эло",
    "openingDefense": "Дебют / Защита", "searchPh": "Поиск дебюта или защиты…",
    "opening": "Дебют", "newGame": "Новая партия",
    "hint": "Выберите Elo и дебют и нажмите «Новая партия».",
    "training": "Тренировка: %@ — вы играете за %@.",
    "freeGame": "Свободная партия — вы играете за %@.",
    "playsCol": "вы играете за %@",
    "white": "Белые", "black": "Чёрные",
    "captured": "Взятые фигуры", "byWhite": "Белыми:", "byBlack": "Чёрными:",
    "moves": "Ходы", "back": "Назад", "forward": "Вперёд", "returnGame": "К партии",
    "turn": "Ходят: %@", "youPlay": "Вы играете: %@",
    "review": "Просмотр: позиция после %d %@ из %d — только чтение",
    "moveOne": "ход", "moveMany": "ходов",
    "engineNoReply": "Движок не ответил.",
    "mateWin": "Мат — вы победили!", "mateLose": "Мат — вы проиграли.",
    "stalemate": "Пат — ничья.", "fifty": "Ничья по правилу 50 ходов.",
    "matWhite": "Белые +%d", "matBlack": "Чёрные +%d", "even": "Равно",
    "language": "Язык",
]}

enum L10nZH { static let s: [String: String] = [
    "eloOpponent": "对手 Elo（引擎）", "elo": "Elo",
    "openingDefense": "开局 / 防御", "searchPh": "搜索开局或防御…",
    "opening": "开局", "newGame": "新对局",
    "hint": "选择 Elo 和开局，然后点击「新对局」。",
    "training": "训练：%@ — 你执%@。",
    "freeGame": "自由对局 — 你执%@。",
    "playsCol": "你执%@",
    "white": "白方", "black": "黑方",
    "captured": "被吃掉的棋子", "byWhite": "白方吃掉：", "byBlack": "黑方吃掉：",
    "moves": "着法", "back": "后退", "forward": "前进", "returnGame": "返回对局",
    "turn": "轮到：%@", "youPlay": "你执：%@",
    "review": "回顾：第 %d/%d 手之后的局面 — 只读",
    "moveOne": "手", "moveMany": "手",
    "engineNoReply": "引擎没有回应。",
    "mateWin": "将杀 — 你赢了！", "mateLose": "将杀 — 你输了。",
    "stalemate": "逼和 — 和棋。", "fifty": "50步规则和棋。",
    "matWhite": "白方 +%d", "matBlack": "黑方 +%d", "even": "均势",
    "language": "语言",
]}

enum L10nAR { static let s: [String: String] = [
    "eloOpponent": "إيلو الخصم (المحرك)", "elo": "إيلو",
    "openingDefense": "افتتاحية / دفاع", "searchPh": "ابحث عن افتتاحية أو دفاع…",
    "opening": "افتتاحية", "newGame": "لعبة جديدة",
    "hint": "اختر الإيلو والافتتاحية ثم اضغط «لعبة جديدة».",
    "training": "تدريب: %@ — أنت تلعب بالـ%@.",
    "freeGame": "لعبة حرة — أنت تلعب بالـ%@.",
    "playsCol": "تلعب بالـ%@",
    "white": "الأبيض", "black": "الأسود",
    "captured": "القطع المأسورة", "byWhite": "أخذها الأبيض:", "byBlack": "أخذها الأسود:",
    "moves": "النقلات", "back": "رجوع", "forward": "تقدم", "returnGame": "عودة إلى اللعبة",
    "turn": "الدور لـ%@", "youPlay": "أنت تلعب: %@",
    "review": "مراجعة: الوضع بعد %d %@ من %d — للقراءة فقط",
    "moveOne": "نقلة", "moveMany": "نقلات",
    "engineNoReply": "لم يردّ المحرك.",
    "mateWin": "كش مات — لقد فزت!", "mateLose": "كش مات — لقد خسرت.",
    "stalemate": "تعادل بالجمود.", "fifty": "تعادل بقاعدة 50 نقلة.",
    "matWhite": "الأبيض +%d", "matBlack": "الأسود +%d", "even": "متعادل",
    "language": "اللغة",
]}

enum L10nHI { static let s: [String: String] = [
    "eloOpponent": "\u{92A}\u{94D}\u{930}\u{924}\u{93F}\u{92A}\u{915}\u{94D}\u{937} \u{915}\u{940} Elo (\u{907}\u{902}\u{91C}\u{928})",
    "elo": "Elo",
    "openingDefense": "\u{913}\u{92A}\u{928}\u{93F}\u{902}\u{917} / \u{921}\u{438}\u{444}\u{947}\u{902}\u{938}",
    "searchPh": "\u{913}\u{92A}\u{928}\u{93F}\u{902}\u{917} \u{92F}\u{93E} \u{921}\u{93F}\u{92B}\u{947}\u{902}\u{938} \u{916}\u{94B}\u{91C}\u{947}\u{902}\u{2026}",
    "opening": "\u{913}\u{92A}\u{928}\u{93F}\u{902}\u{917}",
    "newGame": "\u{928}\u{908} \u{917}\u{947}\u{92E}",
    "hint": "Elo \u{914}\u{930} \u{913}\u{92A}\u{928}\u{93F}\u{902}\u{917} \u{91A}\u{941}\u{928}\u{947}\u{902}, \u{92B}\u{93F}\u{930} \u{AB}\u{928}\u{908} \u{917}\u{947}\u{92E}\u{BB}dabao\u{2026}",
    "training": "\u{905}\u{92D}\u{94D}\u{92F}\u{93E}\u{938}: %@ \u{2014} \u{906}\u{92A} %@ \u{938}\u{947}\u{916}\u{947}\u{932}\u{924}\u{947} \u{939}\u{948}\u{902}\u{964}",
    "freeGame": "\u{92B}\u{94D}\u{930}\u{940}\u{917}\u{947}\u{92E} \u{2014} \u{906}\u{92A} %@ \u{938}\u{947}\u{916}\u{947}\u{932}\u{924}\u{947} \u{939}\u{948}\u{902}\u{964}",
    "playsCol": "\u{906}\u{92A} %@ \u{938}\u{947}\u{916}\u{947}\u{932}\u{924}\u{947} \u{939}\u{948}\u{902}\u{964}",
    "white": "\u{938}\u{92B}\u{93C}\u{947}\u{926}",
    "black": "\u{915}\u{93E}\u{932}\u{93E}",
    "captured": "\u{92A}\u{915}\u{921}\u{93C}\u{940} \u{917}\u{908}\u{68CB}\u{5B50}",
    "byWhite": "\u{938}\u{92B}\u{93C}\u{947}\u{926} \u{928}\u{947} \u{928}\u{947}",
    "byBlack": "\u{915}\u{93E}\u{932}\u{93E} \u{928}\u{947}",
    "moves": "\u{91A}\u{93E}\u{932}\u{947}\u{902}",
    "back": "\u{935}\u{93E}\u{92A}\u{938}",
    "forward": "\u{906}\u{917}\u{947}",
    "returnGame": "\u{916}\u{947}\u{932}\u{92A}\u{930} \u{932}\u{94C}\u{91F}\u{947}\u{902}",
    "turn": "\u{92C}\u{93E}\u{930}\u{940}: %@",
    "youPlay": "\u{906}\u{92A}\u{916}\u{947}\u{932}\u{924}\u{947} \u{939}\u{948}\u{902}: %@",
    "review": "\u{938}\u{92E}\u{940}\u{915}\u{94D}\u{937}\u{93E}: %d \u{92E}\u{947}\u{902} \u{938}\u{947} %d %@\u{92C}\u{93E}\u{926} \u{915}\u{940} situation \u{2014}\u{915}\u{947}\u{935}\u{932} \u{92A}\u{922}\u{93C}\u{928}\u{947} \u{915}\u{947} \u{932}\u{93F}\u{90F}",
    "moveOne": "\u{91A}\u{93E}\u{932}",
    "moveMany": "\u{91A}\u{93E}\u{932}\u{947}\u{902}",
    "engineNoReply": "\u{907}\u{902}\u{91C}\u{928}\u{928}\u{947} \u{928}\u{939}\u{940}\u{902} \u{926}\u{93F}\u{92F}\u{93E}",
    "mateWin": "\u{936}\u{939} \u{645}\u{627}\u{62A} \u{2014} \u{906}\u{92A}\u{91C}\u{940}\u{924} \u{917}\u{90F}!",
    "mateLose": "\u{936}\u{939} \u{645}\u{627}\u{62A} \u{2014} \u{906}\u{92A}\u{939}\u{93E}\u{930} \u{917}\u{90F}!",
    "stalemate": "\u{921}\u{94D}\u{930}\u{949} \u{2014}\u{5FB7}\u{7532}",
    "fifty": "50-\u{91A}\u{93E}\u{932}\u{928}\u{93F}\u{92F}\u{92E} \u{938}\u{947} \u{921}\u{94D}\u{930}\u{949}",
    "matWhite": "\u{938}\u{92B}\u{93C}\u{767D} +%d",
    "matBlack": "\u{915}\u{93E}\u{932}\u{93E} +%d",
    "even": "\u{92C}\u{930}\u{93E}\u{92C}\u{930}",
    "language": "\u{92D}\u{93E}\u{937}\u{93E}",
]}

final class L10n: ObservableObject {
    static let shared = L10n()
    @Published var lang: AppLanguage {
        didSet {
            UserDefaults.standard.set(lang.rawValue, forKey: "appLanguage")
            NotificationCenter.default.post(name: .languageChanged, object: nil)
        }
    }
    init() {
        let raw = UserDefaults.standard.string(forKey: "appLanguage") ?? "en"
        lang = AppLanguage(rawValue: raw) ?? .en
    }
    func t(_ key: String) -> String { lang.t(key) }
    func f(_ key: String, _ args: CVarArg...) -> String { lang.f(key, args) }
    func openingName(_ id: String, italian: String) -> String {
        OpeningsLocalized.localized[id]?[lang.rawValue]
            ?? (lang == .it ? italian : (OpeningsLocalized.localized[id]?["en"] ?? italian))
    }
}

extension Notification.Name {
    static let languageChanged = Notification.Name("languageChanged")
}
