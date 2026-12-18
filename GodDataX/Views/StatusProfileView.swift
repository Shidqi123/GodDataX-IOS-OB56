import SwiftUI
import UIKit

struct NoticeData: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

struct StatusProfileView: View {
    @ObservedObject var authService = AuthService.shared
    @ObservedObject var lang = LanguageManager.shared
    @Binding var isModalActive: Bool
    
    @State private var activeNotice: NoticeData? = nil
    @State private var showingLanguageSheet = false
    @State private var showingARM64Sheet = false
    @State private var currentIOSVersion: String = UIDevice.current.systemVersion
    
    init(isModalActive: Binding<Bool> = .constant(false)) {
        self._isModalActive = isModalActive
    }
    
    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // 1. Real-time Device iOS Compatibility Card
                    GlassCard(borderColor: Color.white.opacity(0.10), cornerRadius: 18) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(lang.text(id: "Informasi Perangkat", en: "Device Information"))
                                .font(.rajdhani(16, weight: .bold))
                                .foregroundColor(.white)
                            
                            specRow(
                                key: lang.text(id: "Kompatibilitas iOS", en: "iOS Compatibility"),
                                value: "iOS \(currentIOSVersion) (\(UIDevice.current.model))",
                                highlightGreen: true
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // 2. Settings & Official Support Channels Card
                    GlassCard(borderColor: Color.white.opacity(0.10), cornerRadius: 18) {
                        VStack(spacing: 2) {
                            ProfileMenuRow(
                                title: lang.text(id: "Bahasa Antarmuka", en: "Interface Language"),
                                trailingText: lang.currentLanguage.title
                            ) {
                                openLanguageSheet()
                            }
                            
                            Divider().background(Color.white.opacity(0.08))
                            
                            ProfileMenuRow(
                                title: lang.text(id: "Pengaturan Tambahan ARM64", en: "Additional ARM64 Settings"),
                                trailingText: lang.text(id: "Atur", en: "Configure")
                            ) {
                                openARM64Sheet()
                            }
                            
                            Divider().background(Color.white.opacity(0.08))
                            
                            ProfileMenuRow(
                                title: lang.text(id: "Saluran Resmi WhatsApp", en: "Official WhatsApp Channel"),
                                trailingText: lang.text(id: "Buka", en: "Open")
                            ) {
                                openSupportURL("https://www.whatsapp.com/channel/0029VbCiXoHBA1f7z76iVB2I")
                            }
                            
                            Divider().background(Color.white.opacity(0.08))
                            
                            ProfileMenuRow(
                                title: lang.text(id: "Komunitas Server Discord", en: "Discord Community Server"),
                                trailingText: lang.text(id: "Gabung", en: "Join")
                            ) {
                                openSupportURL("https://discord.com/invite/5HDEahaFXJ")
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer(minLength: 32)
                }
                .padding(.top, 2)
            }
            .blur(radius: (showingLanguageSheet || showingARM64Sheet || activeNotice != nil) ? 4 : 0)
            
            if showingLanguageSheet || showingARM64Sheet || activeNotice != nil {
                Color.black.opacity(0.62)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        dismissAllModals()
                    }
                    .zIndex(10)
            }
            
            if showingLanguageSheet {
                VStack(spacing: 0) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            dismissAllModals()
                        }
                    LanguagePickerSheet(isPresented: $showingLanguageSheet) {
                        dismissAllModals()
                    }
                }
                .ignoresSafeArea(.all, edges: .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(20)
            }
            
            if showingARM64Sheet {
                VStack(spacing: 0) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            dismissAllModals()
                        }
                    ARM64SettingsSheet(onDismiss: {
                        dismissAllModals()
                    })
                }
                .ignoresSafeArea(.all, edges: .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(25)
            }
            
            if let notice = activeNotice {
                VStack(spacing: 0) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            dismissAllModals()
                        }
                    BottomNoticeCard(
                        title: notice.title,
                        message: notice.message
                    ) {
                        dismissAllModals()
                    }
                }
                .ignoresSafeArea(.all, edges: .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(30)
            }
        }
        .animation(.spring(response: 0.38, dampingFraction: 0.8), value: showingLanguageSheet)
        .animation(.spring(response: 0.38, dampingFraction: 0.8), value: showingARM64Sheet)
        .animation(.spring(response: 0.38, dampingFraction: 0.8), value: activeNotice != nil)
        .onAppear {
            currentIOSVersion = UIDevice.current.systemVersion
            authService.syncUserWithFirebase()
        }
    }
    
    @ViewBuilder
    private func specRow(key: String, value: String, highlightGreen: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(key)
                .font(.system(size: 12.5, weight: .medium))
                .foregroundColor(Color(hex: "D1D5DB"))
            
            Spacer(minLength: 8)
            
            Text(value)
                .font(.rajdhani(14, weight: .bold))
                .foregroundColor(highlightGreen ? Color(hex: "4ADE80") : .white)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 3)
    }
    
    private func openLanguageSheet() {
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred()
        withAnimation(.spring(response: 0.38, dampingFraction: 0.8)) {
            activeNotice = nil
            showingARM64Sheet = false
            showingLanguageSheet = true
            isModalActive = true
        }
    }
    
    private func openARM64Sheet() {
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred()
        withAnimation(.spring(response: 0.38, dampingFraction: 0.8)) {
            activeNotice = nil
            showingLanguageSheet = false
            showingARM64Sheet = true
            isModalActive = true
        }
    }
    
    private func dismissAllModals() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            showingLanguageSheet = false
            showingARM64Sheet = false
            activeNotice = nil
            isModalActive = false
        }
    }
    
    private func openSupportURL(_ urlStr: String) {
        let gen = UIImpactFeedbackGenerator(style: .medium)
        gen.impactOccurred()
        if let url = URL(string: urlStr) {
            UIApplication.shared.open(url)
        }
    }
}

/// Interactive ARM64 Hardware & Engine Settings Sheet
struct ARM64SettingsSheet: View {
    @ObservedObject var engine = GamingEngineService.shared
    @ObservedObject var authService = AuthService.shared
    @ObservedObject var lang = LanguageManager.shared
    var onDismiss: () -> Void
    
    @AppStorage("feat_screen_smooth_drag") private var proMotionSync = false
    @AppStorage("feat_cpu_qos") private var cpuPriorityBoost = false
    @AppStorage("feat_screen_anti_sleep") private var gpuThrottleGuard = false
    @AppStorage("feat_bg_suspend") private var bgTaskSuspend = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(lang.text(id: "Pengaturan Tambahan ARM64", en: "Additional ARM64 Settings"))
                        .font(.rajdhani(20, weight: .bold))
                        .foregroundColor(.white)
                    Text("Apple ARM64 Hardware & Engine Control")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(Color(hex: "D1D5DB"))
                }
                
                Spacer()
                
                Button(action: onDismiss) {
                    Text(lang.text(id: "Tutup", en: "Close"))
                        .font(.rajdhani(14, weight: .bold))
                        .foregroundColor(Color(hex: "D1D5DB"))
                        .padding(.horizontal, 12)
                        .frame(minHeight: 36)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color(hex: "1A1C21"))
                        )
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            VStack(spacing: 10) {
                CustomToggleRow(
                    title: lang.text(id: "120Hz ProMotion Frame Sync", en: "120Hz ProMotion Frame Sync"),
                    subtitle: lang.text(id: "Kunci refresh rate digitizer & frame CADisplayLink", en: "Lock digitizer & CADisplayLink frame refresh rate"),
                    isOn: $proMotionSync,
                    onChange: { val in
                        engine.setScreenSmoothDrag(enabled: val)
                    }
                )
                
                Divider().background(Color.white.opacity(0.08))
                
                CustomToggleRow(
                    title: lang.text(id: "Prioritas Thread CPU ARM64", en: "ARM64 CPU Thread Priority"),
                    subtitle: lang.text(id: "Alokasi thread utama ke User-Interactive QoS", en: "Assign main execution queue to User-Interactive QoS"),
                    isOn: $cpuPriorityBoost,
                    onChange: { val in
                        engine.setHighPerformanceQoS(enabled: val)
                    }
                )
                
                Divider().background(Color.white.opacity(0.08))
                
                CustomToggleRow(
                    title: lang.text(id: "Stabilizer GPU & Anti-Sleep", en: "GPU Guard & Anti-Sleep"),
                    subtitle: lang.text(id: "Jaga layar tetap aktif agar clock GPU tidak turun", en: "Keep display active to avoid GPU clock throttling"),
                    isOn: $gpuThrottleGuard,
                    onChange: { val in
                        engine.setDisplayAntiSleep(enabled: val)
                    }
                )
                
                Divider().background(Color.white.opacity(0.08))
                
                CustomToggleRow(
                    title: lang.text(id: "Suspensi Tugas Background", en: "Background Task Suspension"),
                    subtitle: lang.text(id: "Kurangi beban proses latar di iOS", en: "Throttle background URLSession tasks in iOS"),
                    isOn: $bgTaskSuspend,
                    onChange: { val in
                        engine.setBackgroundSuspension(enabled: val)
                    }
                )
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color(hex: "1A1C21"))
            )
            
            Button(action: {
                engine.openSystemTouchSettings()
            }) {
                HStack {
                    Image(systemName: "hand.tap.fill")
                        .font(.system(size: 14, weight: .bold))
                    Text(lang.text(id: "Buka Pengaturan Sentuhan iOS", en: "Open iOS Touch Accessibility"))
                        .font(.rajdhani(15, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 46)
                .background(Color(hex: "D91B24"))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(TactileScaleButtonStyle())
            
            HStack {
                Text("HWID: \(authService.hwid)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Color(hex: "B8BEC9"))
                    .lineLimit(1)
                Spacer()
                Text(authService.deviceUserId)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Color(hex: "B8BEC9"))
            }
            .padding(.bottom, 18)
        }
        .padding(.horizontal, 22)
        .padding(.top, 20)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(hex: "24272D"))
        .clipShape(RoundedCornerShape(radius: 26, corners: [.topLeft, .topRight]))
        .overlay(
            RoundedCornerShape(radius: 26, corners: [.topLeft, .topRight])
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
    }
}

// Language Picker Sheet using squircle radio boxes (zero circular elements)
struct LanguagePickerSheet: View {
    @ObservedObject var lang = LanguageManager.shared
    @Binding var isPresented: Bool
    var onDismiss: () -> Void
    @State private var searchText: String = ""
    
    let languages: [(id: AppLanguage, title: String)] = [
        (.system, "System Default"),
        (.english, "English"),
        (.indonesian, "Bahasa Indonesia")
    ]
    
    var filteredLanguages: [(id: AppLanguage, title: String)] {
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return languages
        }
        return languages.filter {
            $0.title.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(lang.text(id: "Pilih Bahasa", en: "Select Language"))
                    .font(.rajdhani(22, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: onDismiss) {
                    Text(lang.text(id: "Tutup", en: "Close"))
                        .font(.rajdhani(14, weight: .bold))
                        .foregroundColor(Color(hex: "D1D5DB"))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color(hex: "1A1C21"))
                        )
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal, 22)
            .padding(.top, 20)
            
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Color(hex: "D1D5DB"))
                    .font(.system(size: 14, weight: .semibold))
                
                TextField(lang.text(id: "Cari bahasa", en: "Search language"), text: $searchText)
                    .font(.rajdhani(16, weight: .medium))
                    .foregroundColor(.white)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color(hex: "1A1C21"))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.white.opacity(0.10), lineWidth: 1)
            )
            .padding(.horizontal, 22)
            
            VStack(spacing: 4) {
                ForEach(filteredLanguages, id: \.id) { item in
                    Button(action: {
                        let gen = UIImpactFeedbackGenerator(style: .medium)
                        gen.impactOccurred()
                        lang.setLanguage(item.id)
                        onDismiss()
                    }) {
                        HStack {
                            Text(item.title)
                                .font(.rajdhani(17, weight: .bold))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            ZStack {
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .stroke(
                                        lang.currentLanguage == item.id ? Color(hex: "D91B24") : Color.white.opacity(0.28),
                                        lineWidth: 2
                                    )
                                    .frame(width: 22, height: 22)
                                
                                if lang.currentLanguage == item.id {
                                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                                        .fill(Color(hex: "D91B24"))
                                        .frame(width: 12, height: 12)
                                }
                            }
                        }
                        .padding(.vertical, 13)
                        .padding(.horizontal, 22)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.bottom, 34)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(hex: "24272D"))
        .clipShape(RoundedCornerShape(radius: 26, corners: [.topLeft, .topRight]))
        .overlay(
            RoundedCornerShape(radius: 26, corners: [.topLeft, .topRight])
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
    }
}

struct ProfileMenuRow: View {
    let title: String
    var trailingText: String? = nil
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.rajdhani(15.5, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                if let trailing = trailingText {
                    Text(trailing)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "FCA5A5"))
                }
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color(hex: "D1D5DB"))
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}
