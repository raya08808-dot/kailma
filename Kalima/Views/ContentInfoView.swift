import SwiftUI

/// Content philosophy, safety guidance, when to consult a specialist, and references.
struct ContentInfoView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                section("فلسفة المحتوى") {
                    Text("«\(PhraseLibrary.philosophy)»").font(.headline)
                    Text("نستثمر الروتين اليومي واللعب في بيئة لغوية ثرية: نتبع اهتمام الطفل، نعلّق، ونعيد صياغة كلامه بدون إعلان الخطأ. الإشارة والنظرة والصوت والكلمة كلها محاولات تواصل تستحق الاهتمام.")
                        .font(.callout).foregroundStyle(Theme.text2)
                }

                section("إرشادات السلامة") {
                    bullet("لا تحجبي الماء أو الطعام أو الراحة أو المساعدة للحصول على استجابة لفظية.")
                    bullet("لا تجبري الطفل على النظر أو التكرار.")
                    bullet("لا تسحبي وسيلة التواصل البديلة.")
                    bullet("عند الضيق توقفي واستجيبي للحاجة أولًا.")
                    bullet("في الاستحمام لا تعرضيه لحرارة غير آمنة للتدريب.")
                }

                section("متى نستشير مختصًا") {
                    bullet("استمرار صعوبات الفهم أو التعبير أو تعثر التواصل: استشيري مختص النطق واللغة.")
                    bullet("عند الاشتباه بمشكلة سمعية: راجعي السمع.")
                    bullet("فقدان مهارات مكتسبة يستدعي تقييمًا طبيًا.")
                    bullet("الألم الشديد أو صعوبة التنفس أو البلع الحادة تستدعي رعاية طبية عاجلة.")
                }

                section("المراجع") {
                    Text("المحتوى مبني على دليل أعدّته مدربة نطق وتخاطب. هذه نسخة أولية تنتظر المراجعة العلمية النهائية.")
                        .font(.callout)
                    reference("ASHA: Spoken Language Disorders",
                              "https://www.asha.org/practice-portal/clinical-topics/spoken-language-disorders/")
                    reference("Cleave et al. (2015): The Efficacy of Recasts in Language Intervention, a Systematic Review and Meta-Analysis",
                              "https://pmc.ncbi.nlm.nih.gov/articles/PMC4450887/")
                    reference("Roberts & Kaiser (2011): The Effectiveness of Parent-Implemented Language Interventions, a Meta-Analysis",
                              "https://doi.org/10.1044/1058-0360(2011/10-0055)")
                    Text("هذه المراجع تدعم إطار التدخل بمشاركة الأسرة وإعادة الصياغة، ولا تعني ثبوت فاعلية التطبيق. التطبيق لا يحل محل التقييم أو العلاج المتخصص.")
                        .font(.footnote).foregroundStyle(Theme.text2)
                }
            }
            .padding(20)
        }
        .background(Theme.background)
        .navigationTitle("المحتوى والسلامة")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline).foregroundStyle(Theme.mint)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•").foregroundStyle(Theme.mint)
            Text(text).font(.callout)
        }
    }

    @ViewBuilder
    private func reference(_ title: String, _ urlString: String) -> some View {
        if let url = URL(string: urlString) {
            Link(destination: url) {
                Text(title).font(.footnote).multilineTextAlignment(.leading)
            }
        } else {
            Text(title).font(.footnote)
        }
    }
}
