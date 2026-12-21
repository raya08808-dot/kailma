import Foundation

struct Phrase: Identifiable, Hashable {
    let id: String
    let routine: RoutineKind
    let text: String          // the phrase the mother says
    let steps: [String]       // 3 short steps
    let hint: String          // "if he doesn't respond"
}

/// PLACEHOLDER CONTENT. Replace with wording reviewed by a speech-language specialist
/// before TestFlight / usability testing.
enum PhraseLibrary {
    private static let steps = [
        "قولي الجملة وأريه الشي",
        "انتظري 5 ثواني، خليه يحاول",
        "احتفلي بأي محاولة"
    ]
    private static let hint = "لو ما رد، جربي وقت ثاني بنشاط ثاني ولا تضغطي عليه"

    static let all: [Phrase] = [
        Phrase(id: "meal-1", routine: .meal, text: "ماء… تبي ماء؟", steps: steps, hint: hint),
        Phrase(id: "meal-2", routine: .meal, text: "خبز… تبي خبز؟", steps: steps, hint: hint),
        Phrase(id: "meal-3", routine: .meal, text: "كمان؟ تبي كمان؟", steps: steps, hint: hint),
        Phrase(id: "bath-1", routine: .bath, text: "ماء… ماء دافي", steps: steps, hint: hint),
        Phrase(id: "bath-2", routine: .bath, text: "رغوة… رغوة كثيرة", steps: steps, hint: hint),
        Phrase(id: "play-1", routine: .play, text: "كرة… ارمي الكرة", steps: steps, hint: hint),
        Phrase(id: "play-2", routine: .play, text: "فوق… تحت", steps: steps, hint: hint),
        Phrase(id: "sleep-1", routine: .sleep, text: "نوم… تصبح على خير", steps: steps, hint: hint),
    ]

    static func phrases(for routine: RoutineKind) -> [Phrase] {
        let list = all.filter { $0.routine == routine }
        return list.isEmpty ? all : list
    }
}
