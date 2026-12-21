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

    private static func make(_ routine: RoutineKind, _ prefix: String, _ texts: [String]) -> [Phrase] {
        texts.enumerated().map { i, t in
            Phrase(id: "\(prefix)-\(i + 1)", routine: routine, text: t, steps: steps, hint: hint)
        }
    }

    static let all: [Phrase] =
        make(.meal, "meal", [
            "ماء… تبي ماء؟", "خبز… تبي خبز؟", "كمان؟ تبي كمان؟", "حليب… حليب بارد",
            "تمر… ياااي تمر", "موز… تبي موز؟", "بيض… بيض يمّي", "لقمة… افتح فمك",
            "مرة ثانية… تبي زيادة؟", "خلاص… خلصنا", "كوب… كوب ماء", "يلا… يلا ناكل"
        ]) +
        make(.bath, "bath", [
            "ماء… ماء دافي", "رغوة… رغوة كثيرة", "بطة… وين البطة؟", "صابون… صابون ريحته حلوة",
            "غسّل… غسّل يدك", "فوق… صب الماء فوق", "بارد… لا بارد", "راس… اغسل راسك",
            "فقاعة… فقاعة طارت", "ناشف… نشّف يدك", "خلاص… خلص الحمام", "يلا… يلا نتحمم"
        ]) +
        make(.play, "play", [
            "كرة… ارمي الكرة", "فوق… تحت", "سيارة… سيارة تمشي", "وقف… يلا وقف",
            "بيت… نبني بيت", "دب… جا الدب", "صفّق… صفّق معي", "وين؟… وين الكرة؟",
            "لعبة… أبي لعبة", "ارفع… ارفع يدك", "كمان… ارمي كمان", "طاح… طاح الدب"
        ]) +
        make(.sleep, "sleep", [
            "نوم… تصبح على خير", "ليل… جا الليل", "نوم… الدب ينام", "سرير… يلا السرير",
            "ضو… طفّي الضو", "قمر… شوف القمر", "بطانية… غطّي الدب", "كتاب… نقرأ كتاب",
            "باي… باي باي", "بوسة… بوسة حلوة", "هس… هس، نوم", "تعال… تعال ننام"
        ])

    static func phrases(for routine: RoutineKind) -> [Phrase] {
        let list = all.filter { $0.routine == routine }
        return list.isEmpty ? all : list
    }
}
