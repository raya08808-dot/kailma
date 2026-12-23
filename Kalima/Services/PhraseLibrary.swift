import Foundation

/// One daily-routine card. Content comes from the speech-language specialist's guide
/// (first draft, pending final scientific review).
struct RoutineCard: Identifiable, Hashable {
    let id: String
    let routine: RoutineKind
    let emoji: String
    let goal: String        // الهدف الوظيفي
    let bank: [String]      // graded language bank: one word, two words, a short sentence
    let guidance: String    // إرشاد الأم
    let indicator: String   // مؤشر المتابعة
}

enum PhraseLibrary {
    /// Shown on every card when the child does not respond.
    static let noResponse = "لو ما استجاب: قدمي نموذجًا طبيعيًا وتقبلي الصمت أو الإشارة، ثم واصلي الروتين دون ضغط."

    static let philosophy = "لا تجعلي كل موقف مع طفلك اختبارًا للغة، بل اجعلي كل موقف فرصة لاكتسابها."

    static let cards: [RoutineCard] = [
        RoutineCard(
            id: "meal", routine: .meal, emoji: "🍚",
            goal: "طلب المزيد أو الرفض",
            bank: ["زيادة", "أبغى زيادة", "أبغى زيادة رز"],
            guidance: "قدمي خيارين من الطعام المناسب. علقي: رز، رز لذيذ. إذا أشار إلى الرز فقولي: تبغى رز؟ وقدميه.",
            indicator: "تسجيل طلب أو رفض بأي وسيلة."),
        RoutineCard(
            id: "drink", routine: .drink, emoji: "💧",
            goal: "التعبير عن العطش",
            bank: ["موية", "أبغى موية", "أبغى موية باردة"],
            guidance: "عند طلب الماء قولي: موية، تبغى موية؟ قدمي الماء مباشرة. إذا قال موية، وسعيها: تقصد أبغى موية. دون إلزامه بالتكرار.",
            indicator: "تسجيل وسيلة الطلب وهل بادر الطفل."),
        RoutineCard(
            id: "play", routine: .play, emoji: "⚽",
            goal: "الاختيار وتبادل الدور",
            bank: ["دوري", "الحين دوري", "أبغى ألعب معك"],
            guidance: "اختاري لعبة يحبها الطفل. علقي أثناء اللعب: الكرة تدور. استخدمي دوري ودورك، وتقبلي الإشارة.",
            indicator: "تسجيل المبادرة أو تبادل الدور."),
        RoutineCard(
            id: "dress", routine: .dress, emoji: "👕",
            goal: "الاختيار وطلب المساعدة",
            bank: ["ساعديني", "ماما ساعديني", "ساعديني ألبس الجزمة"],
            guidance: "اعرضي خيارين مناسبين. إذا مد يده للقميص فقولي: تبغى القميص الأزرق؟ ثم ساعديه.",
            indicator: "تسجيل الاختيار أو طلب المساعدة."),
        RoutineCard(
            id: "bath", routine: .bath, emoji: "🛁",
            goal: "وصف الإحساس والتوقف",
            bank: ["حار", "الموية حارة", "الموية حارة علي"],
            guidance: "علقي على الماء الآمن: الموية دافية. تقبلي أي إشارة لعدم الارتياح وأوقفي ما يزعجه فورًا. لا تعرضيه لحرارة غير آمنة للتدريب.",
            indicator: "تسجيل التعبير عن الإحساس أو الرفض."),
        RoutineCard(
            id: "sleep", routine: .sleep, emoji: "🛏️",
            goal: "التعبير عن الحاجة والراحة",
            bank: ["بطانية", "أبغى بطانية", "غطيني بالبطانية"],
            guidance: "خلال الاستعداد للنوم علقي بهدوء: بطانية ناعمة. إذا أشار إليها فقولي: تبغى بطانية؟ وقدميها.",
            indicator: "تسجيل طلب الراحة أو التعبير عن الرغبة."),
    ]

    static func card(for routine: RoutineKind) -> RoutineCard {
        cards.first { $0.routine == routine } ?? cards[0]
    }
}
