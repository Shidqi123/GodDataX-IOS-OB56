import SwiftUI
import UIKit

struct TactileScaleButtonStyle: ButtonStyle {
    var pressedScale: CGFloat = 0.968
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressedScale : 1.0)
            .brightness(configuration.isPressed ? 0.03 : 0.0)
            .animation(.spring(response: 0.24, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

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
                .interpolation(.high)
                .scaledToFit()
                .padding(5)
                .frame(width: 58, height: 58)
                .background(Color(hex: "24272D"))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.16), lineWidth: 1)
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
    var onSelectTab: ((Int) -> Void)? = nil
    @ObservedObject var lang = LanguageManager.shared
    
    @State private var dropletStretchX: CGFloat = 1.0
    @State private var dropletStretchY: CGFloat = 1.0
    @State private var specularBoost: Double = 0.0
    @State private var dragTranslationX: CGFloat? = nil
    
    private var tabs: [(index: Int, icon: String, title: String)] {
        [
            (0, "gamecontroller", "Game"),
            (1, "info.circle", "Info"),
            (2, "slider.horizontal.3", lang.text(id: "Fitur", en: "Features"))
        ]
    }
    
    var body: some View {
        GeometryReader { geo in
            let inset: CGFloat = 5
            let innerWidth = max(1, geo.size.width - inset * 2)
            let pillWidth = innerWidth / CGFloat(tabs.count)
            let baseOffset = CGFloat(selectedTab) * pillWidth
            let currentOffset: CGFloat = {
                if let dragX = dragTranslationX {
                    return min(max(0, baseOffset + dragX), innerWidth - pillWidth)
                }
                return baseOffset
            }()
            
            ZStack(alignment: .leading) {
                // Single persistent Liquid Glass refractive lens pill (never recreated across tab changes)
                ZStack {
                    LiquidGlassBlurView(style: .systemChromeMaterialDark)
                        .opacity(0.65)
                    
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.30 + specularBoost * 0.14),
                            Color.white.opacity(0.10),
                            Color.white.opacity(0.22 + specularBoost * 0.10)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
                .frame(width: pillWidth, height: 38)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.68 + specularBoost * 0.22),
                                    Color.white.opacity(0.16),
                                    Color.white.opacity(0.42 + specularBoost * 0.15)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.15
                        )
                )
                .shadow(color: Color.black.opacity(0.28), radius: 8, x: 0, y: 3)
                .scaleEffect(x: dropletStretchX, y: dropletStretchY)
                .offset(x: inset + currentOffset)
                .allowsHitTesting(false)
                
                // Tab Labels & Icons Row
                HStack(spacing: 0) {
                    ForEach(tabs, id: \.index) { item in
                        let isSelected = selectedTab == item.index
                        Button(action: { triggerTabSwitch(to: item.index) }) {
                            HStack(spacing: 6) {
                                Image(systemName: item.icon)
                                    .font(.system(size: 13.5, weight: isSelected ? .bold : .medium))
                                    .foregroundColor(isSelected ? .white : Color(hex: "D1D5DB"))
                                
                                Text(item.title)
                                    .font(.rajdhani(14.5, weight: .bold))
                                    .foregroundColor(isSelected ? .white : Color(hex: "D1D5DB"))
                            }
                            .scaleEffect(isSelected ? 1.04 : 1.0)
                            .animation(.spring(response: 0.30, dampingFraction: 0.72), value: isSelected)
                            .frame(width: pillWidth, height: 48)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(PlainButtonStyle())
                        .accessibilityLabel(item.title)
                    }
                }
                .padding(.horizontal, inset)
            }
            .frame(width: geo.size.width, height: 48)
            .gesture(
                DragGesture(minimumDistance: 10)
                    .onChanged { value in
                        guard !UIAccessibility.isReduceMotionEnabled else { return }
                        withAnimation(.interactiveSpring(response: 0.20, dampingFraction: 0.82)) {
                            dragTranslationX = value.translation.width
                            dropletStretchX = 1.07
                            dropletStretchY = 0.94
                            specularBoost = 0.8
                        }
                    }
                    .onEnded { value in
                        let landedCenter = baseOffset + value.translation.width + (pillWidth * 0.5)
                        let targetIndex = min(max(0, Int(landedCenter / pillWidth)), tabs.count - 1)
                        dragTranslationX = nil
                        triggerTabSwitch(to: targetIndex, forceSpringSettle: true)
                    }
            )
        }
        .frame(height: 48)
        .background(
            ZStack {
                LiquidGlassBlurView(style: .systemUltraThinMaterialDark)
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.16),
                        Color.white.opacity(0.05),
                        Color.white.opacity(0.11)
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
                            Color.white.opacity(0.45),
                            Color.white.opacity(0.12),
                            Color.white.opacity(0.28)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.28), radius: 16, x: 0, y: 7)
    }
    
    private func triggerTabSwitch(to index: Int, forceSpringSettle: Bool = false) {
        if selectedTab == index && !forceSpringSettle { return }
        
        if selectedTab != index {
            let haptic = UISelectionFeedbackGenerator()
            haptic.selectionChanged()
        }
        
        if UIAccessibility.isReduceMotionEnabled {
            if let onSelectTab = onSelectTab {
                onSelectTab(index)
            } else {
                selectedTab = index
            }
            dropletStretchX = 1.0
            dropletStretchY = 1.0
            specularBoost = 0.0
            return
        }
        
        let distance = CGFloat(abs(index - selectedTab))
        let peakStretchX: CGFloat = distance > 1 ? 1.16 : 1.10
        let peakStretchY: CGFloat = distance > 1 ? 0.90 : 0.93
        
        withAnimation(.easeOut(duration: 0.11)) {
            dropletStretchX = peakStretchX
            dropletStretchY = peakStretchY
            specularBoost = 1.0
        }
        
        withAnimation(.spring(response: 0.38, dampingFraction: 0.72, blendDuration: 0.12)) {
            if let onSelectTab = onSelectTab {
                onSelectTab(index)
            } else {
                selectedTab = index
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.13) {
            withAnimation(.spring(response: 0.34, dampingFraction: 0.70)) {
                dropletStretchX = 1.0
                dropletStretchY = 1.0
                specularBoost = 0.0
            }
        }
    }
}

/// GPU-friendly inverse Circular Reveal curtain shape (punches a radial opening from 0pt out to full screen corners using eoFill)
struct ReverseCircularRevealShape: Shape {
    var progress: CGFloat
    
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addRect(rect)
        
        let clamped = max(0, min(1, progress))
        let maxRadius = hypot(rect.width, rect.height) * 0.68
        let currentRadius = maxRadius * clamped
        if currentRadius > 0.5 {
            let center = CGPoint(x: rect.midX, y: rect.midY)
            path.addEllipse(in: CGRect(
                x: center.x - currentRadius,
                y: center.y - currentRadius,
                width: currentRadius * 2,
                height: currentRadius * 2
            ))
        }
        return path
    }
}

/// Expanding refractive shockwave ring tracing the Circular Reveal edge during IPA launch
struct CircularRevealRimShape: Shape {
    var progress: CGFloat
    
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let clamped = max(0, min(1, progress))
        let maxRadius = hypot(rect.width, rect.height) * 0.68
        let currentRadius = maxRadius * clamped
        if currentRadius > 1 {
            let center = CGPoint(x: rect.midX, y: rect.midY)
            path.addEllipse(in: CGRect(
                x: center.x - currentRadius,
                y: center.y - currentRadius,
                width: currentRadius * 2,
                height: currentRadius * 2
            ))
        }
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
            withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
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
