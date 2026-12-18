import SwiftUI
import UIKit

struct GlassCard<Content: View>: View {
    let content: Content
    var borderColor: Color = Color.white.opacity(0.10)
    var cornerRadius: CGFloat = 18
    
    init(borderColor: Color = Color.white.opacity(0.10), cornerRadius: CGFloat = 18, @ViewBuilder content: () -> Content) {
        self.borderColor = borderColor
        self.cornerRadius = cornerRadius
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color(hex: "24272D"))
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(borderColor, lineWidth: 1)
                    )
            )
    }
}

struct TopUserProfileHeader: View {
    @ObservedObject var authService = AuthService.shared
    @ObservedObject var lang = LanguageManager.shared
    @State private var countdownString: String = AuthService.getOB56CountdownString()
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        HStack(spacing: 14) {
            Image("logo")
                .resizable()
                .scaledToFill()
                .frame(width: 58, height: 58)
                .background(Color.black)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                )
            
            VStack(alignment: .leading, spacing: 3) {
                Text(authService.deviceUserId)
                    .font(.rajdhani(22, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(lang.text(
                    id: "Aktif s/d \(AppConfig.targetOBVersion) (\(countdownString))",
                    en: "Active until \(AppConfig.targetOBVersion) (\(countdownString))"
                ))
                .font(.system(size: 12.5, weight: .medium))
                .foregroundColor(.white)
                .lineLimit(1)
            }
            
            Spacer(minLength: 0)
        }
        .onAppear {
            countdownString = authService.getLiveCountdownString(dayLabel: lang.text(id: "Hari", en: "Days"))
        }
        .onReceive(timer) { _ in
            countdownString = authService.getLiveCountdownString(dayLabel: lang.text(id: "Hari", en: "Days"))
        }
    }
}

struct LiquidGlassBlurView: UIViewRepresentable {
    var style: UIBlurEffect.Style = .systemUltraThinMaterialDark
    
    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: style))
    }
    
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = UIBlurEffect(style: style)
    }
}

struct LiquidGlassSegmentedNavBar: View {
    @Binding var selectedTab: Int
    @ObservedObject var lang = LanguageManager.shared
    @Namespace private var glassNamespace
    @State private var isDropletStretching: Bool = false
    
    private var tabs: [(index: Int, icon: String, title: String)] {
        [
            (0, "gamecontroller", "Game"),
            (1, "info.circle", "Info"),
            (2, "slider.horizontal.3", lang.text(id: "Fitur", en: "Features"))
        ]
    }
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(tabs, id: \.index) { item in
                let isSelected = selectedTab == item.index
                Button(action: { selectTab(item.index) }) {
                    HStack(spacing: 6) {
                        Image(systemName: item.icon)
                            .font(.system(size: 13.5, weight: isSelected ? .bold : .medium))
                            .foregroundColor(isSelected ? .white : Color(hex: "D1D5DB"))
                        
                        Text(item.title)
                            .font(.rajdhani(14.5, weight: .bold))
                            .foregroundColor(isSelected ? .white : Color(hex: "D1D5DB"))
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(
                        ZStack {
                            if isSelected {
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color.white.opacity(0.26),
                                                Color.white.opacity(0.12)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .overlay(
                                        Capsule()
                                            .stroke(
                                                LinearGradient(
                                                    colors: [
                                                        Color.white.opacity(0.55),
                                                        Color.white.opacity(0.14),
                                                        Color.white.opacity(0.32)
                                                    ],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 1.1
                                            )
                                    )
                                    .shadow(color: Color.black.opacity(0.24), radius: 8, x: 0, y: 2)
                                    .frame(height: 38)
                                    .scaleEffect(
                                        x: isDropletStretching ? 1.12 : 1.0,
                                        y: isDropletStretching ? 0.93 : 1.0
                                    )
                                    .matchedGeometryEffect(id: "LiquidGlassActiveDroplet", in: glassNamespace)
                            }
                        }
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())
                .accessibilityLabel(item.title)
            }
        }
        .padding(5)
        .frame(height: 48)
        .background(
            ZStack {
                LiquidGlassBlurView(style: .systemUltraThinMaterialDark)
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.15),
                        Color.white.opacity(0.05),
                        Color.white.opacity(0.10)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
            .clipShape(Capsule())
        )
        .overlay(
            Capsule()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.42),
                            Color.white.opacity(0.12),
                            Color.white.opacity(0.26)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.28), radius: 18, x: 0, y: 8)
    }
    
    private func selectTab(_ index: Int) {
        guard selectedTab != index else { return }
        let haptic = UIImpactFeedbackGenerator(style: .light)
        haptic.impactOccurred()
        
        if UIAccessibility.isReduceMotionEnabled {
            selectedTab = index
            return
        }
        
        withAnimation(.easeOut(duration: 0.14)) {
            isDropletStretching = true
        }
        withAnimation(.interactiveSpring(response: 0.36, dampingFraction: 0.74, blendDuration: 0.15)) {
            selectedTab = index
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            withAnimation(.interactiveSpring(response: 0.30, dampingFraction: 0.76)) {
                isDropletStretching = false
            }
        }
    }
}

struct CircularRevealMaskShape: Shape {
    var progress: CGFloat
    
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let maxRadius = hypot(rect.width, rect.height) * 0.65
        let minRadius: CGFloat = 52
        let currentRadius = minRadius + (maxRadius - minRadius) * max(0, min(1, progress))
        var path = Path()
        path.addEllipse(in: CGRect(
            x: center.x - currentRadius,
            y: center.y - currentRadius,
            width: currentRadius * 2,
            height: currentRadius * 2
        ))
        return path
    }
}

struct CustomToggleRow: View {
    let title: String
    let subtitle: String
    @Binding var isOn: Bool
    var onChange: ((Bool) -> Void)? = nil
    
    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.rajdhani(15, weight: .bold))
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.rajdhani(13, weight: .medium))
                    .foregroundColor(Color(hex: "D1D5DB"))
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer(minLength: 12)
            
            GamingToggle(isOn: $isOn, onChange: onChange)
        }
        .padding(.vertical, 4)
    }
}

struct GamingToggle: View {
    @Binding var isOn: Bool
    var onChange: ((Bool) -> Void)? = nil
    
    var body: some View {
        Button(action: {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.74)) {
                isOn.toggle()
            }
            onChange?(isOn)
        }) {
            ZStack(alignment: isOn ? .trailing : .leading) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isOn ? Color(hex: "D91B24") : Color(hex: "1A1C21"))
                    .frame(width: 50, height: 28)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(isOn ? Color(hex: "D91B24") : Color.white.opacity(0.18), lineWidth: 1)
                    )
                
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color.white)
                    .frame(width: 22, height: 22)
                    .padding(.horizontal, 3)
                    .shadow(color: Color.black.opacity(0.30), radius: 2, y: 1)
            }
            .frame(minWidth: 50, minHeight: 44)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
