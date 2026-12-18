import SwiftUI

struct TouchMatrixCard: View {
    @ObservedObject var engine = GamingEngineService.shared
    @ObservedObject var lang = LanguageManager.shared
    
    var body: some View {
        GlassCard(borderColor: Color.white.opacity(0.18), cornerRadius: 18) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(lang.text(id: "GDX Touch Matrix (Sumbu X & Y)", en: "GDX Touch Matrix (X & Y Axis)"))
                            .font(.rajdhani(17, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text(lang.text(id: "Kalibrasi rasio drag shot UITouch real-time", en: "Real-time UITouch drag shot calibration"))
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundColor(Color(hex: "D1D5DB"))
                    }
                    
                    Spacer()
                    
                    GamingToggle(isOn: $engine.isMasterTouchEnabled) { _ in
                        let haptic = UIImpactFeedbackGenerator(style: .medium)
                        haptic.impactOccurred()
                    }
                }
                
                if engine.isMasterTouchEnabled {
                    VStack(alignment: .leading, spacing: 14) {
                        Divider().background(Color.white.opacity(0.08))
                        
                        CustomLevelSlider(
                            title: lang.text(id: "GDX Sens 1 (Horizontal X)", en: "GDX Sens 1 (Horizontal X)"),
                            level: $engine.sensXLevel,
                            minLevel: 1,
                            maxLevel: 7,
                            isEnabled: engine.isMasterTouchEnabled,
                            onChange: { val in
                                engine.updateSensXLevel(val)
                            }
                        )
                        
                        CustomLevelSlider(
                            title: lang.text(id: "GDX Sens 2 (Vertikal Y)", en: "GDX Sens 2 (Vertical Y)"),
                            level: $engine.sensYLevel,
                            minLevel: 1,
                            maxLevel: 7,
                            isEnabled: engine.isMasterTouchEnabled,
                            onChange: { val in
                                engine.updateSensYLevel(val)
                            }
                        )
                    }
                    .transition(.opacity)
                }
            }
            .animation(.spring(response: 0.38, dampingFraction: 0.82), value: engine.isMasterTouchEnabled)
        }
    }
}

struct CustomLevelSlider: View {
    let title: String
    @Binding var level: Int
    var minLevel: Int = 1
    var maxLevel: Int = 7
    var isEnabled: Bool = true
    var onChange: ((Int) -> Void)? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.rajdhani(15, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("Level: \(level)")
                    .font(.rajdhani(15, weight: .bold))
                    .foregroundColor(Color(hex: "FCA5A5"))
            }
            
            GeometryReader { geometry in
                let totalWidth = geometry.size.width
                let thumbWidth: CGFloat = 10
                let thumbHeight: CGFloat = 22
                let trackHeight: CGFloat = 8
                
                let progress = CGFloat(level - minLevel) / CGFloat(maxLevel - minLevel)
                let activeWidth = progress * (totalWidth - thumbWidth)
                
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(Color(hex: "1A1C21"))
                        .frame(height: trackHeight)
                        .frame(maxWidth: .infinity)
                    
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(Color(hex: "D91B24"))
                        .frame(width: max(trackHeight, activeWidth + (thumbWidth / 2)), height: trackHeight)
                    
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(Color.white)
                        .frame(width: thumbWidth, height: thumbHeight)
                        .overlay(
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .stroke(Color(hex: "D91B24"), lineWidth: 2)
                        )
                        .offset(x: activeWidth)
                }
                .frame(height: thumbHeight)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            guard isEnabled else { return }
                            let touchX = max(0, min(gesture.location.x, totalWidth - thumbWidth))
                            let ratio = touchX / (totalWidth - thumbWidth)
                            let newLevel = minLevel + Int(round(ratio * CGFloat(maxLevel - minLevel)))
                            let clamped = max(minLevel, min(newLevel, maxLevel))
                            if clamped != level {
                                level = clamped
                                let haptic = UISelectionFeedbackGenerator()
                                haptic.selectionChanged()
                                onChange?(clamped)
                            }
                        }
                )
            }
            .frame(height: 24)
            .opacity(isEnabled ? 1.0 : 0.45)
        }
    }
}
