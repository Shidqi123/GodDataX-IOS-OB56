import SwiftUI

struct ThermalGuardCard: View {
    @ObservedObject var engine = GamingEngineService.shared
    @ObservedObject var lang = LanguageManager.shared
    @State private var cooldownProgress: CGFloat = 0.0
    @State private var isCooldownSuccess: Bool = false
    
    var isElevatedHeat: Bool {
        engine.simulatedTemperature >= 38.0 || engine.thermalState == .serious || engine.thermalState == .critical
    }
    
    var thermalBadgeColor: Color {
        isElevatedHeat ? Color(hex: "FCA5A5") : Color(hex: "4ADE80")
    }
    
    var thermalTitle: String {
        if engine.simulatedTemperature >= 42.0 || engine.thermalState == .critical {
            return lang.text(id: "Kritis (Overheat)", en: "Critical Overheat")
        } else if engine.simulatedTemperature >= 38.0 || engine.thermalState == .serious {
            return lang.text(id: "Panas (Throttling)", en: "Hot (Throttling)")
        } else if engine.simulatedTemperature >= 34.5 || engine.thermalState == .fair {
            return lang.text(id: "Hangat (Stabil)", en: "Warm (Stable)")
        } else {
            return lang.text(id: "Optimal (Stabil)", en: "Optimal (Stable)")
        }
    }
    
    var body: some View {
        GlassCard(borderColor: Color.white.opacity(0.10), cornerRadius: 18) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center) {
                    Text("GDX Thermal Shield")
                        .font(.rajdhani(17, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text(thermalTitle)
                        .font(.rajdhani(11.5, weight: .bold))
                        .foregroundColor(thermalBadgeColor)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(thermalBadgeColor.opacity(0.14))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(thermalBadgeColor, lineWidth: 1)
                                )
                        )
                }
                
                HStack(alignment: .center, spacing: 12) {
                    HStack(alignment: .lastTextBaseline, spacing: 3) {
                        Text(String(format: "%.1f", engine.simulatedTemperature))
                            .font(.rajdhani(32, weight: .bold))
                            .foregroundColor(.white)
                        Text("°C SoC")
                            .font(.rajdhani(16, weight: .bold))
                            .foregroundColor(Color(hex: "FCA5A5"))
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        ForEach(0..<8) { index in
                            RoundedRectangle(cornerRadius: 2, style: .continuous)
                                .fill(barColor(for: index))
                                .frame(width: 7, height: 20)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color(hex: "1A1C21"))
                )
                
                CustomToggleRow(
                    title: "Auto Thermal Guard",
                    subtitle: lang.text(
                        id: "Otomatis membersihkan cache sementara saat status termal iOS meningkat.",
                        en: "Automatically clears app temporary cache when iOS thermal state rises."
                    ),
                    isOn: $engine.isThermalGuardActive
                )
                
                Button(action: {
                    guard !engine.isCoolingInProgress else { return }
                    cooldownProgress = 0.0
                    isCooldownSuccess = false
                    let dynamicDuration = engine.computeCooldownDuration()
                    engine.triggerEmergencyCooldown(customDuration: dynamicDuration)
                    
                    withAnimation(.easeInOut(duration: dynamicDuration)) {
                        cooldownProgress = 1.0
                    }
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + dynamicDuration) {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            isCooldownSuccess = true
                        }
                    }
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + dynamicDuration + 1.2) {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            isCooldownSuccess = false
                            cooldownProgress = 0.0
                        }
                    }
                }) {
                    ZStack {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color(hex: "1A1C21"))
                                
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color(hex: "D91B24"))
                                    .frame(width: engine.isCoolingInProgress ? max(0, min(geo.size.width, geo.size.width * cooldownProgress)) : geo.size.width)
                            }
                        }
                        
                        Text(isCooldownSuccess
                             ? lang.text(id: "Pembersihan Selesai", en: "Cleanup Completed")
                             : (engine.isCoolingInProgress
                                ? lang.text(id: "Membersihkan Cache...", en: "Clearing Cache...")
                                : lang.text(id: "Bersihkan Cache Sekarang", en: "Clear Cache Now")))
                            .font(.rajdhani(15, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .disabled(engine.isCoolingInProgress)
                
                if !engine.lastCooldownMessage.isEmpty {
                    Text(engine.lastCooldownMessage)
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(Color(hex: "D1D5DB"))
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color(hex: "1A1C21"))
                        )
                }
            }
        }
    }
    
    private func barColor(for index: Int) -> Color {
        let maxActiveBars: Int
        switch engine.thermalState {
        case .nominal: maxActiveBars = 3
        case .fair: maxActiveBars = 5
        case .serious: maxActiveBars = 7
        case .critical: maxActiveBars = 8
        @unknown default: maxActiveBars = 3
        }
        
        if index < maxActiveBars {
            return isElevatedHeat ? Color(hex: "D91B24") : Color(hex: "4ADE80")
        } else {
            return Color.white.opacity(0.12)
        }
    }
}
