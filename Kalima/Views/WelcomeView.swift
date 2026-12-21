import SwiftUI

/// The one welcome screen. Shown for 3 seconds when the app opens (returning users)
/// and as the first onboarding page (new users).
struct WelcomeView: View {
    @State private var appeared = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            VStack(spacing: 22) {
                Spacer()
                KalimaLogo()
                    .frame(width: 96, height: 96)
                    .scaleEffect(appeared ? 1 : 0.4)
                    .animation(.spring(response: 0.7, dampingFraction: 0.5), value: appeared)
                VStack(spacing: 2) {
                    Text("Kalima")
                        .font(.system(size: 44, weight: .bold))
                    Text("كلمة")
                        .font(.system(size: 22))
                        .foregroundStyle(Theme.mint)
                }
                .opacity(appeared ? 1 : 0)
                .animation(.easeOut(duration: 0.6).delay(0.3), value: appeared)
                Text("أهلاً فيك 👋\nجملة صغيرة كل يوم،\nوفرحة كبيرة بكل كلمة")
                    .font(.system(size: 17))
                    .lineSpacing(6)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.text.opacity(0.85))
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.6).delay(0.6), value: appeared)
                Spacer()
                Spacer()
            }
            .padding(24)
        }
        .onAppear { appeared = true }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("كلمة. جملة صغيرة كل يوم، وفرحة كبيرة بكل كلمة")
    }
}

/// The smiling sun logo, drawn in code (no image file needed).
struct KalimaLogo: View {
    var body: some View {
        Canvas { ctx, size in
            let s = size.width / 80

            // Face
            let face = Path(ellipseIn: CGRect(x: 12 * s, y: 16 * s, width: 56 * s, height: 56 * s))
            ctx.fill(face, with: .radialGradient(
                Gradient(colors: [Color(hex: 0xFFE49A), Color(hex: 0xFFC247)]),
                center: CGPoint(x: 34 * s, y: 36 * s),
                startRadius: 0, endRadius: 40 * s))

            // Cheeks
            for x in [24.0, 56.0] {
                ctx.fill(Path(ellipseIn: CGRect(x: (x - 5) * s, y: 45 * s, width: 10 * s, height: 10 * s)),
                         with: .color(Color(hex: 0xFF8D6E).opacity(0.5)))
            }

            // Eyes
            let ink = Color(hex: 0x2A1D05)
            for x in [31.0, 49.0] {
                ctx.fill(Path(ellipseIn: CGRect(x: (x - 4) * s, y: 37 * s, width: 8 * s, height: 8 * s)),
                         with: .color(ink))
            }

            // Smile
            var smile = Path()
            smile.move(to: CGPoint(x: 32 * s, y: 52 * s))
            smile.addQuadCurve(to: CGPoint(x: 48 * s, y: 52 * s), control: CGPoint(x: 40 * s, y: 61 * s))
            ctx.stroke(smile, with: .color(ink), style: StrokeStyle(lineWidth: 3.5 * s, lineCap: .round))

            // Sparkle rays
            var rays = Path()
            rays.move(to: CGPoint(x: 40 * s, y: 6 * s));  rays.addLine(to: CGPoint(x: 40 * s, y: 14 * s))
            rays.move(to: CGPoint(x: 18 * s, y: 16 * s)); rays.addLine(to: CGPoint(x: 23 * s, y: 22 * s))
            rays.move(to: CGPoint(x: 62 * s, y: 16 * s)); rays.addLine(to: CGPoint(x: 57 * s, y: 22 * s))
            ctx.stroke(rays, with: .color(Color(hex: 0xFFD166)), style: StrokeStyle(lineWidth: 4 * s, lineCap: .round))
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    WelcomeView()
}
