import SwiftUI

struct FeaturesView: View {
    @ObservedObject var lang = LanguageManager.shared
    @ObservedObject var engine = GamingEngineService.shared
    
    @AppStorage("feat_screen_smooth_drag") private var smoothDrag = false
    @AppStorage("feat_touch_sampling_boost") private var touchSampling = false
    @AppStorage("feat_screen_anti_sleep") private var antiSleep = false
    @AppStorage("feat_cpu_qos") private var cpuQoS = false
    @AppStorage("feat_memory_purge") private var memoryPurge = false
    
    @AppStorage("feat_network_qos") private var networkQoS = false
    @AppStorage("feat_dns_optimize") private var dnsOptimize = false
    @AppStorage("feat_audio_latency") private var audioLatency = false
    @AppStorage("feat_bg_suspend") private var bgSuspend = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // 1. GDX Touch Matrix (X & Y Sliders)
                TouchMatrixCard()
                    .padding(.horizontal, 20)
                
                // 2. GDX Thermal Shield
                ThermalGuardCard()
                    .padding(.horizontal, 20)
                
                // 3. System Engine Optimizations
                GlassCard(borderColor: Color.white.opacity(0.10), cornerRadius: 18) {
                    VStack(spacing: 12) {
                        CustomToggleRow(
                            title: "GDX Drag Inertia",
                            subtitle: lang.text(id: "Kalibrasi inersia digitizer agar tarikan licin", en: "Calibrate digitizer inertia for smoother drag shots"),
                            isOn: $smoothDrag,
                            onChange: { val in
                                engine.setScreenSmoothDrag(enabled: val)
                            }
                        )
                        
                        Divider().background(Color.white.opacity(0.08))
                        
                        CustomToggleRow(
                            title: lang.text(id: "Responsif Sentuhan Ekstrem", en: "Extreme Touch Response"),
                            subtitle: lang.text(id: "Pangkas latensi sampling digitizer untuk respon instan", en: "Minimize digitizer polling latency for instant input"),
                            isOn: $touchSampling,
                            onChange: { val in
                                engine.setTouchSamplingBoost(enabled: val)
                            }
                        )
                        
                        Divider().background(Color.white.opacity(0.08))
                        
                        CustomToggleRow(
                            title: lang.text(id: "Stabilizer Layar & Anti-Throttling GPU", en: "Anti-Sleep & GPU Throttle Guard"),
                            subtitle: lang.text(id: "Cegah layar meredup otomatis agar clock GPU stabil", en: "Prevent auto dimming to keep GPU clocks stable"),
                            isOn: $antiSleep,
                            onChange: { val in
                                engine.setDisplayAntiSleep(enabled: val)
                            }
                        )
                        
                        Divider().background(Color.white.opacity(0.08))
                        
                        CustomToggleRow(
                            title: lang.text(id: "Prioritas Thread CPU Utama", en: "High CPU Thread QoS"),
                            subtitle: lang.text(id: "Tingkatkan antrian proses sistem ke User-Interactive", en: "Elevate process queue to User-Interactive QoS"),
                            isOn: $cpuQoS,
                            onChange: { val in
                                engine.setHighPerformanceQoS(enabled: val)
                            }
                        )
                        
                        Divider().background(Color.white.opacity(0.08))
                        
                        CustomToggleRow(
                            title: lang.text(id: "Pembersih Berkas Cache & Temp RAM", en: "Temp Cache & RAM Purge"),
                            subtitle: lang.text(id: "Kosongkan alokasi berkas sementara untuk meringankan memori", en: "Clear temp storage files and signal memory heap trim"),
                            isOn: $memoryPurge,
                            onChange: { val in
                                engine.setMemoryPurge(enabled: val)
                            }
                        )
                        
                        Divider().background(Color.white.opacity(0.08))
                        
                        CustomToggleRow(
                            title: lang.text(id: "DNS Gaming Cloudflare 1.1.1.1", en: "Cloudflare 1.1.1.1 Gaming DNS"),
                            subtitle: lang.text(id: "Kurangi packet loss & stabilkan socket jaringan", en: "Route network lookups to 1.1.1.1 to reduce packet loss"),
                            isOn: $dnsOptimize,
                            onChange: { val in
                                engine.setDNSOptimizer(enabled: val)
                            }
                        )
                        
                        Divider().background(Color.white.opacity(0.08))
                        
                        CustomToggleRow(
                            title: lang.text(id: "Prioritas Socket & Audio 5ms", en: "Gaming Socket & 5ms Audio"),
                            subtitle: lang.text(id: "Alokasikan bandwidth prioritas tinggi & kurangi delay suara", en: "Prioritize socket buffer and 5ms audio session"),
                            isOn: $networkQoS,
                            onChange: { val in
                                engine.setNetworkQoS(enabled: val)
                                audioLatency = val
                                engine.setLowLatencyAudio(enabled: val)
                            }
                        )
                        
                        Divider().background(Color.white.opacity(0.08))
                        
                        CustomToggleRow(
                            title: lang.text(id: "Suspensi Tugas Background", en: "Background Task Suspension"),
                            subtitle: lang.text(id: "Turunkan prioritas proses latar agar CPU fokus ke game", en: "Lower background task priority to keep CPU focused on game"),
                            isOn: $bgSuspend,
                            onChange: { val in
                                engine.setBackgroundSuspension(enabled: val)
                            }
                        )
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer(minLength: 32)
            }
            .padding(.top, 2)
        }
        .onAppear {
            engine.applyAllSettings()
        }
    }
}
