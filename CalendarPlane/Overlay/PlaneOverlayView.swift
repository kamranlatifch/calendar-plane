import SwiftUI

struct PlaneOverlayView: View {
    let title: String
    let timeText: String
    @State private var xOffset: CGFloat = -1100
    @State private var propellerAngle: Double = 0

    var body: some View {
        GeometryReader { proxy in
            HStack(alignment: .center, spacing: 0) {
                banner
                towRopes
                CartoonPlaneView(propellerAngle: propellerAngle)
            }
            .shadow(color: .black.opacity(0.2), radius: 10, y: 5)
            .offset(x: xOffset, y: proxy.size.height * 0.2)
            .onAppear {
                withAnimation(.linear(duration: 0.35).repeatForever(autoreverses: false)) {
                    propellerAngle = 360
                }
                withAnimation(.easeInOut(duration: Config.overlayAnimationSeconds)) {
                    xOffset = proxy.size.width + 1100
                }
            }
        }
        .ignoresSafeArea()
    }

    private var towRopes: some View {
        VStack(spacing: 18) {
            Capsule()
                .fill(Color(white: 0.55))
                .frame(width: 56, height: 2.5)
            Capsule()
                .fill(Color(white: 0.55))
                .frame(width: 56, height: 2.5)
        }
        .padding(.horizontal, 2)
    }

    private var banner: some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .truncationMode(.tail)

            Text(timeText)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.95))
                .lineLimit(1)
        }
        .padding(.leading, 22)
        .padding(.trailing, 16)
        .padding(.vertical, 8)
        .background {
            SwallowtailBannerShape()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.22, green: 0.52, blue: 0.96),
                            Color(red: 0.12, green: 0.36, blue: 0.82),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay {
                    SwallowtailBannerShape()
                        .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                }
        }
        .fixedSize(horizontal: true, vertical: true)
    }
}

private struct CartoonPlaneView: View {
    let propellerAngle: Double

    private let planeYellow = Color(red: 1.0, green: 0.78, blue: 0.12)
    private let planeYellowDark = Color(red: 0.95, green: 0.68, blue: 0.08)

    var body: some View {
        ZStack {
            tailFin
            fuselage
            wing
            cockpit
            pilot
            propeller
        }
        .frame(width: 118, height: 72)
    }

    private var tailFin: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(planeYellowDark)
            .frame(width: 10, height: 26)
            .offset(x: -46, y: -4)
    }

    private var fuselage: some View {
        Capsule()
            .fill(planeYellow)
            .overlay {
                Capsule()
                    .stroke(planeYellowDark.opacity(0.35), lineWidth: 1.5)
            }
            .frame(width: 78, height: 32)
            .offset(x: -8)
    }

    private var wing: some View {
        RoundedRectangle(cornerRadius: 5)
            .fill(planeYellow.opacity(0.95))
            .overlay {
                RoundedRectangle(cornerRadius: 5)
                    .stroke(planeYellowDark.opacity(0.25), lineWidth: 1)
            }
            .frame(width: 54, height: 12)
            .offset(x: -10, y: -16)
    }

    private var cockpit: some View {
        Ellipse()
            .fill(Color(red: 0.55, green: 0.82, blue: 0.92))
            .frame(width: 22, height: 16)
            .offset(x: 4, y: -6)
    }

    private var pilot: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.96, green: 0.82, blue: 0.68))
                .frame(width: 14, height: 14)

            // Aviator cap
            Capsule()
                .fill(Color(red: 0.45, green: 0.28, blue: 0.14))
                .frame(width: 16, height: 7)
                .offset(y: -5)

            // Goggles
            HStack(spacing: 1) {
                Circle().fill(Color(red: 0.35, green: 0.55, blue: 0.85)).frame(width: 5, height: 5)
                Circle().fill(Color(red: 0.35, green: 0.55, blue: 0.85)).frame(width: 5, height: 5)
            }
            .offset(y: -1)

            // Waving hand
            Circle()
                .fill(Color(red: 0.96, green: 0.82, blue: 0.68))
                .frame(width: 6, height: 6)
                .offset(x: 10, y: -4)

            // Scarf
            Capsule()
                .fill(Color(red: 0.45, green: 0.78, blue: 0.82))
                .frame(width: 18, height: 5)
                .rotationEffect(.degrees(-18))
                .offset(x: -14, y: 4)
        }
        .offset(x: 4, y: -10)
    }

    private var propeller: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.25))
                .frame(width: 22, height: 22)

            ZStack {
                ForEach(0..<3, id: \.self) { index in
                    Capsule()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 20, height: 3)
                        .offset(x: 10)
                        .rotationEffect(.degrees(Double(index) * 120))
                }
            }
            .rotationEffect(.degrees(propellerAngle))
        }
        .offset(x: 34)
    }
}

private struct SwallowtailBannerShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let tailDepth: CGFloat = 18

        path.move(to: CGPoint(x: 0, y: rect.height * 0.22))
        path.addLine(to: CGPoint(x: tailDepth, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: tailDepth, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height * 0.78))
        path.closeSubpath()

        return path
    }
}
