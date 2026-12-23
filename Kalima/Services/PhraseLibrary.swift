import Foundation

/// One daily-routine card. Content comes from the speech-language specialist's guide
/// (first draft, pending final scientific review).
struct RoutineCard: Identifiable, Hashable {
    let id: String
    let routine: RoutineKind
    let emoji: String
    let goal: String        // الهدف الوظيفي
    let early: [String]     // level 1: gesture, sound, picture (draft, pending specialist review)
    let bank: [String]      // level 2-3: one word, two words, a short sentence
    let guidance: String    // إرشاد الأم
    let indicator: String   // مؤشر المتابعة

    /// The same card, showing only the phrases that fit the child's level.
    func adapted(to level: CommunicationLevel) -> RoutineCard {
        let shown: [String]
        switch level {
        case .early: shown = early
        case .word: shown = Array(bank.prefix(2))
        case .phrase: shown = Array(bank.suffix(2))
        }
        return RoutineCard(id: id, routine: routine, emoji: emoji, goal: goal,
                           early: early, bank: shown, guidance: guidance, indicator: indicator)
    }
}

enum PhraseLibrary {
    /// Shown on every card when the child does not respond.
    static let noResponse = "لو ما استجاب: قدمي نموذجًا طبيعيًا وتقبلي الصمت أو الإشارة، ثم واصلي الروتين دون ضغط."

    static let philosophy = "لا تجعلي كل موقف مع طفلك اختبارًا للغة، بل اجعلي كل موقف فرصة لاكتسابها."

    static let cards: [RoutineCard] = [
        RoutineCard(
            id: "meal", routine: .meal, emoji: "🍚",
            goal: "طلب المزيد أو الرفض",
            early: ["أشيري إشارة «زيادة» وقولي: زيادة",
                    "اصدري صوتًا قريبًا «زِـ…» وانتظري",
                    "أرينه صورة الأكل وقولي: رز"],
            bank: ["زيادة", "أبغى زيادة", "أبغى زيادة رز"],
            guidance: "قدمي خيارين من الطعام المناسب. علقي: رز، رز لذيذ. إذا أشار إلى الرز فقولي: تبغى رز؟ وقدميه.",
            indicator: "تسجيل طلب أو رفض بأي وسيلة."),
        RoutineCard(
            id: "drink", routine: .drink, emoji: "💧",
            goal: "التعبير عن العطش",
            early: ["أشيري لكوب الماء وقولي: موية",
                    "اصدري صوتًا قريبًا «مـ…» وانتظري",
                    "أرينه صورة الماء وقولي: موية"],
            bank: ["موية", "أبغى موية", "أبغى موية باردة"],
            guidance: "عند طلب الماء قولي: موية، تبغى موية؟ قدمي الماء مباشرة. إذا قال موية، وسعيها: تقصد أبغى موية. دون إلزامه بالتكرار.",
            indicator: "تسجيل وسيلة الطلب وهل بادر الطفل."),
        RoutineCard(
            id: "play", routine: .play, emoji: "⚽",
            goal: "الاختيار وتبادل الدور",
            early: ["مدي يدك لتبادل الكرة وقولي: دوري",
                    "اصدري صوتًا قريبًا «دو…» وانتظري",
                    "أرينه صورة اللعبة وقولي: كرة"],
            bank: ["دوري", "الحين دوري", "أبغى ألعب معك"],
            guidance: "اختاري لعبة يحبها الطفل. علقي أثناء اللعب: الكرة تدور. استخدمي دوري ودورك، وتقبلي الإشارة.",
            indicator: "تسجيل المبادرة أو تبادل الدور."),
        RoutineCard(
            id: "dress", routine: .dress, emoji: "👕",
            goal: "الاختيار وطلب المساعدة",
            early: ["قدمي القميص بيدك وقولي: ساعديني",
                    "اصدري صوتًا قريبًا «سا…» وانتظري",
                    "أرينه صورة اللبس وقولي: قميص"],
            bank: ["ساعديني", "ماما ساعديني", "ساعديني ألبس الجزمة"],
            guidance: "اعرضي خيارين مناسبين. إذا مد يده للقميص فقولي: تبغى القميص الأزرق؟ ثم ساعديه.",
            indicator: "تسجيل الاختيار أو طلب المساعدة."),
        RoutineCard(
            id: "bath", routine: .bath, emoji: "🛁",
            goal: "وصف الإحساس والتوقف",
            early: ["دعيه يلمس الماء الآمن بيده وقولي: دافية",
                    "اصدري صوتًا قريبًا «دا…» وانتظري",
                    "أرينه صورة الاستحمام وقولي: موية"],
            bank: ["حار", "الموية حارة", "الموية حارة علي"],
            guidance: "علقي على الماء الآمن: الموية دافية. تقبلي أي إشارة لعدم الارتياح وأوقفي ما يزعجه فورًا. لا تعرضيه لحرارة غير آمنة للتدريب.",
            indicator: "تسجيل التعبير عن الإحساس أو الرفض."),
        RoutineCard(
            id: "sleep", routine: .sleep, emoji: "🛏️",
            goal: "التعبير عن الحاجة والراحة",
            early: ["ضمي البطانية وقولي: بطانية",
                    "اصدري صوتًا قريبًا «بـ…» وانتظري",
                    "أرينه صورة البطانية وقولي: بطانية"],
            bank: ["بطانية", "أبغى بطانية", "غطيني بالبطانية"],
            guidance: "خلال الاستعداد للنوم علقي بهدوء: بطانية ناعمة. إذا أشار إليها فقولي: تبغى بطانية؟ وقدميها.",
            indicator: "تسجيل طلب الراحة أو التعبير عن الرغبة."),
    ]

    static func card(for routine: RoutineKind, level: CommunicationLevel = .word) -> RoutineCard {
        (cards.first { $0.routine == routine } ?? cards[0]).adapted(to: level)
    }
}
