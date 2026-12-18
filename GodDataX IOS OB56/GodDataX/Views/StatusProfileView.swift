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
    
    init(isModalActive: Binding<Bool> = .constant(false)) {
        self._isModalActive = isModalActive
    }
    
    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // 1. Device & Build Specifications Card (Matches Screen 03 in Figma)
                    GlassCard(borderColor: Color.white.opacity(0.10), cornerRadius: 18) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(lang.text(id: "Informasi Perangkat & Build IPA", en: "Device & IPA Build Info"))
                                .font(.rajdhani(16, weight: .bold))
                                .foregroundColor(.white)
                            
                            specRow(
                                key: lang.text(id: "Versi Aplikasi", en: "App Version"),
                                value: "GodDataX iOS \(AppConfig.appVersion)",
                                highlightGreen: false
                            )
                            Divider().background(Color.white.opacity(0.08))
                            
                            specRow(
                                key: lang.text(id: "Target Patch Game", en: "Target Game Patch"),
                                value: "Free Fire \(AppConfig.targetOBVersion) (ARM64 Hook)",
                                highlightGreen: false
                            )
                            Divider().background(Color.white.opacity(0.08))
                            
                            specRow(
                                key: lang.text(id: "Kompatibilitas iOS", en: "iOS Compatibility"),
                                value: AppConfig.supportedVersions,
                                highlightGreen: false
                            )
                            Divider().background(Color.white.opacity(0.08))
                            
                            specRow(
                                key: lang.text(id: "Status Keychain", en: "Keychain Status"),
                                value: lang.text(id: "1 Lisensi = 1 Perangkat Aktif", en: "1 License = 1 Active Device"),
                                highlightGreen: true
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // 2. Settings & Official Support Channels Card (Matches Screen 03 in Figma)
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
                                trailingText: lang.text(id: "Aktif", en: "Active")
                            ) {
                                showNotice(
                                    title: lang.text(id: "Pengaturan Tambahan ARM64", en: "Additional ARM64 Settings"),
                                    message: lang.text(
                                        id: "Optimasi sistem hardware Apple ARM64 aktif.\nHWID: \(authService.hwid)\nID Perangkat: \(authService.deviceUserId)",
                                        en: "Apple ARM64 hardware optimization active.\nHWID: \(authService.hwid)\nDevice ID: \(authService.deviceUserId)"
                                    )
                                )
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
            .blur(radius: (showingLanguageSheet || activeNotice != nil) ? 4 : 0)
            
            if showingLanguageSheet || activeNotice != nil {
                Color.black.opacity(0.62)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        dismissAllModals()
                    }
                    .zIndex(10)
            }
            
            if showingLanguageSheet {
                VStack {
                    Spacer()
                    LanguagePickerSheet(isPresented: $showingLanguageSheet) {
                        dismissAllModals()
                    }
                }
                .ignoresSafeArea(.all, edges: .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(20)
            }
            
            if let notice = activeNotice {
                VStack {
                    Spacer()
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
        .animation(.spring(response: 0.38, dampingFraction: 0.8), value: activeNotice != nil)
        .onAppear {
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
            showingLanguageSheet = true
            isModalActive = true
        }
    }
    
    private func showNotice(title: String, message: String) {
        let gen = UIImpactFeedbackGenerator(style: .medium)
        gen.impactOccurred()
        withAnimation(.spring(response: 0.38, dampingFraction: 0.8)) {
            showingLanguageSheet = false
            activeNotice = NoticeData(title: title, message: message)
            isModalActive = true
        }
    }
    
    private func dismissAllModals() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            showingLanguageSheet = false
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
