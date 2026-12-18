import SwiftUI

enum FeatureFilterTab: String, CaseIterable, Identifiable {
    case all
    case gdx
    case optimize
    
    var id: String { rawValue }
    
    func title(lang: LanguageManager) -> String {
        switch self {
        case .all: return lang.text(id: "Semua", en: "All")
        case .gdx: return lang.text(id: "Fitur GDX", en: "GDX Touch")
        case .optimize: return lang.text(id: "Optimasi", en: "Optimize")
        }
    }
    
    var iconName: String {
        switch self {
        case .all: return "gamecontroller.fill"
        case .gdx: return "hand.tap.fill"
        case .optimize: return "gearshape.fill"
        }
    }
}

struct FeaturesView: View {
    @ObservedObject var lang = LanguageManager.shared
    @ObservedObject var engine = GamingEngineService.shared
    
    @State private var selectedFilter: FeatureFilterTab = .all
    
    @AppStorage("feat_screen_smooth_drag") private var smoothDrag = false
    @AppStorage("feat_touch_sampling_boost") private var touchSampling = false
    @AppStorage("feat_memory_purge") private var memoryPurge = false
    @AppStorage("feat_bg_suspend") private var bgSuspend = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // Header + Active Module Pill
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(lang.text(id: "Fitur GDX", en: "GDX Features"))
                            .font(.goddatax(28, weight: .bold))
                            .foregroundColor(.white)
                        Text(lang.text(id: "Konfigurasi Sentuhan & Pembersih iOS", en: "Touch Config & iOS Cleanup"))
                            .font(.goddatax(12, weight: .medium))
                            .foregroundColor(Color(hex: "B8BEC9"))
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 6) {
                        Text("AKTIF")
                            .font(.goddatax(10.5, weight: .bold))
                            .foregroundColor(Color(hex: "FCA5A5"))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(Color(hex: "D91B24").opacity(0.24))
                            )
                        
                        Text("\(engine.activeOptimizationsCount) / 6")
                            .font(.goddatax(12.5, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color(hex: "24272D"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(Color.white.opacity(0.10), lineWidth: 1)
                            )
                    )
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                // Category Filter Pills (Semua | Fitur GDX | Optimasi)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(FeatureFilterTab.allCases) { tab in
                            let isSelected = selectedFilter == tab
                            Button(action: {
                                let gen = UISelectionFeedbackGenerator()
                                gen.selectionChanged()
                                withAnimation(.spring(response: 0.30, dampingFraction: 0.78)) {
                                    selectedFilter = tab
                                }
                            }) {
                                HStack(spacing: 7) {
                                    Image(systemName: tab.iconName)
                                        .font(.system(size: 13, weight: .semibold))
                                    Text(tab.title(lang: lang))
                                        .font(.goddatax(13.5, weight: .bold))
                                }
                                .foregroundColor(isSelected ? .white : Color(hex: "D1D5DB"))
                                .padding(.horizontal, 16)
                                .frame(minHeight: 40)
                                .background(
                                    Capsule()
                                        .fill(isSelected ? Color(hex: "D91B24") : Color(hex: "24272D"))
                                        .overlay(
                                            Capsule()
                                                .stroke(isSelected ? Color(hex: "D91B24") : Color.white.opacity(0.10), lineWidth: 1)
                                        )
                                )
                            }
                            .buttonStyle(TactileScaleButtonStyle())
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                // Section: Fitur GDX
                if selectedFilter == .all || selectedFilter == .gdx {
                    VStack(alignment: .leading, spacing: 12) {
                        sectionHeader(lang.text(id: "Fitur Sentuhan GDX", en: "GDX Touch Features"))
                        
                        TouchMatrixCard()
                            .padding(.horizontal, 20)
                        
                        GlassCard(borderColor: Color.white.opacity(0.10), cornerRadius: 18) {
                            VStack(spacing: 12) {
                                CustomToggleRow(
                                    title: "GDX Frame Sync",
                                    subtitle: lang.text(
                                        id: "Menjalankan CADisplayLink untuk menjaga sinkronisasi refresh frame di dalam aplikasi.",
                                        en: "Runs CADisplayLink to maintain frame refresh synchronization inside the app."
                                    ),
                                    isOn: $smoothDrag,
                                    onChange: { val in
                                        engine.setScreenSmoothDrag(enabled: val)
                                    }
                                )
                                
                                Divider().background(Color.white.opacity(0.08))
                                
                                CustomToggleRow(
                                    title: lang.text(id: "Respons Sentuhan UI", en: "UI Touch Response"),
                                    subtitle: lang.text(
                                        id: "Menyiapkan feedback haptic dan loop tracking RunLoop pada antarmuka GodDataX.",
                                        en: "Prepares haptic feedback and RunLoop tracking mode in the GodDataX interface."
                                    ),
                                    isOn: $touchSampling,
                                    onChange: { val in
                                        engine.setTouchSamplingBoost(enabled: val)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
                
                // Section: Optimasi
                if selectedFilter == .all || selectedFilter == .optimize {
                    VStack(alignment: .leading, spacing: 12) {
                        sectionHeader(lang.text(id: "Optimasi & Termal", en: "Optimization & Thermal"))
                        
                        ThermalGuardCard()
                            .padding(.horizontal, 20)
                        
                        GlassCard(borderColor: Color.white.opacity(0.10), cornerRadius: 18) {
                            VStack(spacing: 12) {
                                CustomToggleRow(
                                    title: lang.text(id: "Pembersih Cache & Temp", en: "Temp & Cache Cleanup"),
                                    subtitle: lang.text(
                                        id: "Menghapus cache URLCache serta berkas sementara di folder temporary aplikasi.",
                                        en: "Clears URLCache and temporary files in the app temporary directory."
                                    ),
                                    isOn: $memoryPurge,
                                    onChange: { val in
                                        engine.setMemoryPurge(enabled: val)
                                    }
                                )
                                
                                Divider().background(Color.white.opacity(0.08))
                                
                                CustomToggleRow(
                                    title: lang.text(id: "Suspensi Tugas Background", en: "Background Task Suspension"),
                                    subtitle: lang.text(
                                        id: "Menurunkan prioritas antrean URLSession yang berjalan di latar belakang aplikasi.",
                                        en: "Lowers the priority of background URLSession tasks running in the app."
                                    ),
                                    isOn: $bgSuspend,
                                    onChange: { val in
                                        engine.setBackgroundSuspension(enabled: val)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
                
                Spacer(minLength: 96)
            }
        }
        .onAppear {
            engine.applyAllSettings()
        }
    }
    
    @ViewBuilder
    private func sectionHeader(_ text: String) -> some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(Color(hex: "D91B24"))
                .frame(width: 3.5, height: 16)
            Text(text)
                .font(.goddatax(15, weight: .bold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 20)
    }
}
