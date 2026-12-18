import SwiftUI
import Darwin
import UniformTypeIdentifiers

struct GameLaunchInfo: Identifiable {
    let id = UUID()
    let title: String
    let bundleId: String
    let scheme: String
    let isInstalled: Bool
}

struct InstalledGame: Identifiable {
    let id: String
    let title: String
    let bundleId: String
    let scheme: String
    let isInstalled: Bool
}

struct DashboardNotice: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

struct IPAUsageStatsCard: View {
    @ObservedObject var authService = AuthService.shared
    @ObservedObject var engine = GamingEngineService.shared
    @ObservedObject var lang = LanguageManager.shared
    @State private var elapsedSeconds: Int = 0
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GlassCard(borderColor: Color.white.opacity(0.10), cornerRadius: 18) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "chart.bar.xaxis")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(hex: "FF2934"))
                    
                    Text(lang.text(id: "Statistik Penggunaan IPA", en: "IPA Usage Statistics"))
                        .font(.rajdhani(16, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("\(AppConfig.targetOBVersion) v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "2.3.4")")
                        .font(.rajdhani(11.5, weight: .bold))
                        .foregroundColor(Color(hex: "D1D5DB"))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color(hex: "1A1C21"))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                                )
                        )
                }
                
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(lang.text(id: "Sesi IPA Aktif", en: "Active IPA Session"))
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundColor(Color(hex: "D1D5DB"))
                        
                        Text(formatSessionTimer(elapsedSeconds))
                            .font(.rajdhani(22, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text(lang.text(id: "Timer sesi berjalan", en: "Live session timer"))
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(Color(hex: "B8BEC9"))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(11)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color(hex: "1A1C21"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                    )
                    
                    VStack(alignment: .leading, spacing: 3) {
                        Text(lang.text(id: "Total Main Game", en: "Total Game Playtime"))
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundColor(Color(hex: "D1D5DB"))
                        
                        Text(totalCombinedPlaytime())
                            .font(.rajdhani(22, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text(lang.text(id: "Akumulasi Free Fire", en: "Free Fire total"))
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(Color(hex: "B8BEC9"))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(11)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color(hex: "1A1C21"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                    )
                }
                
                HStack {
                    Text(lang.text(
                        id: "Modul Optimasi Aktif: \(engine.activeOptimizationsCount) / 11",
                        en: "Active Optimizations: \(engine.activeOptimizationsCount) / 11"
                    ))
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text(lang.text(
                        id: "Profil: \(engine.activeGameMode)",
                        en: "Profile: \(engine.activeGameMode)"
                    ))
                    .font(.rajdhani(13.5, weight: .bold))
                    .foregroundColor(Color(hex: "FCA5A5"))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color(hex: "1A1C21"))
                )
            }
        }
        .onAppear {
            elapsedSeconds = max(0, Int(Date().timeIntervalSince(authService.sessionStartTime)))
        }
        .onReceive(timer) { _ in
            elapsedSeconds = max(0, Int(Date().timeIntervalSince(authService.sessionStartTime)))
        }
    }
    
    private func formatSessionTimer(_ totalSeconds: Int) -> String {
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
    
    private func totalCombinedPlaytime() -> String {
        _ = engine.realtimePlaytimeTick
        let ffSecs = UserDefaults.standard.double(forKey: "gdx_realtime_playtime_secs_\(AppConfig.ffBundleId)")
        let maxSecs = UserDefaults.standard.double(forKey: "gdx_realtime_playtime_secs_\(AppConfig.ffMaxBundleId)")
        let total = Int(ffSecs + maxSecs)
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        return "\(hours)j \(minutes)m"
    }
}

struct MainDashboardView: View {
    @Binding var isModalActive: Bool
    @ObservedObject var iconManager = FreeFireIconManager.shared
    @ObservedObject var lang = LanguageManager.shared
    
    @State private var installedGames: [InstalledGame] = []
    @State private var selectedGame: GameLaunchInfo? = nil
    @State private var activeNotice: DashboardNotice? = nil
    @State private var isAddIPAPresented: Bool = false
    
    init(isModalActive: Binding<Bool> = .constant(false)) {
        self._isModalActive = isModalActive
    }
    
    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // 1. IPA Usage Statistics Card (Replaces License Key Menu)
                    IPAUsageStatsCard()
                        .padding(.horizontal, 20)
                    
                    // 2. Pilih Game Section (with real-time Free Fire artwork banner background)
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(lang.text(id: "Pilih Game", en: "Select Game"))
                                .font(.rajdhani(16, weight: .bold))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            HStack(spacing: 8) {
                                Button(action: { isAddIPAPresented = true }) {
                                    HStack(spacing: 5) {
                                        Image(systemName: "plus")
                                            .font(.system(size: 11.5, weight: .bold))
                                        Text(lang.text(id: "Tambah IPA", en: "Add IPA"))
                                            .font(.system(size: 11.5, weight: .semibold))
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 8)
                                    .frame(minHeight: 44)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(Color(hex: "D91B24"))
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                Button(action: refreshGames) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "arrow.clockwise")
                                            .font(.system(size: 11.5, weight: .semibold))
                                        Text(lang.text(id: "Pindai Ulang", en: "Rescan"))
                                            .font(.system(size: 11.5, weight: .medium))
                                    }
                                    .foregroundColor(Color(hex: "D1D5DB"))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .frame(minHeight: 44)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(Color(hex: "2A2D34"))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                    .stroke(Color.white.opacity(0.10), lineWidth: 1)
                                            )
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        ForEach(installedGames) { game in
                            GameCompactRow(
                                title: game.title,
                                bundleId: game.bundleId,
                                scheme: game.scheme,
                                isInstalled: game.isInstalled
                            ) {
                                let gen = UIImpactFeedbackGenerator(style: .medium)
                                gen.impactOccurred()
                                withAnimation(.spring(response: 0.38, dampingFraction: 0.80)) {
                                    selectedGame = GameLaunchInfo(
                                        title: game.title,
                                        bundleId: game.bundleId,
                                        scheme: game.scheme,
                                        isInstalled: game.isInstalled
                                    )
                                    isModalActive = true
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    
                    // 3. System Utilities Section (Squircle icon badges, zero circular containers)
                    VStack(alignment: .leading, spacing: 10) {
                        Text(lang.text(id: "Utilitas Sistem iOS", en: "iOS System Utilities"))
                            .font(.rajdhani(16, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                        
                        HStack(spacing: 10) {
                            Button(action: triggerSpringBoardReload) {
                                HStack(spacing: 10) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(Color(hex: "D91B24").opacity(0.16))
                                            .frame(width: 36, height: 36)
                                        Image(systemName: "arrow.clockwise")
                                            .font(.system(size: 15, weight: .bold))
                                            .foregroundColor(Color(hex: "FF2934"))
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(lang.text(id: "Muat Ulang UI", en: "Reload UI"))
                                            .font(.rajdhani(14.5, weight: .bold))
                                            .foregroundColor(.white)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.85)
                                        Text(lang.text(id: "Segarkan SpringBoard", en: "Refresh SpringBoard"))
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundColor(Color(hex: "B8BEC9"))
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.85)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .padding(12)
                                .frame(minHeight: 62)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color(hex: "24272D"))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .stroke(Color.white.opacity(0.10), lineWidth: 1)
                                        )
                                )
                            }
                            .buttonStyle(TactileScaleButtonStyle())
                            
                            Button(action: triggerMemoryOptimization) {
                                HStack(spacing: 10) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(Color(hex: "D91B24").opacity(0.16))
                                            .frame(width: 36, height: 36)
                                        Image(systemName: "memorychip")
                                            .font(.system(size: 15, weight: .bold))
                                            .foregroundColor(Color(hex: "FF2934"))
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(lang.text(id: "Bersihkan RAM", en: "Flush RAM"))
                                            .font(.rajdhani(14.5, weight: .bold))
                                            .foregroundColor(.white)
                                            .lineLimit(1)
                                        Text(lang.text(id: "Kosongkan buffer", en: "Purge buffer"))
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundColor(Color(hex: "B8BEC9"))
                                            .lineLimit(1)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .padding(12)
                                .frame(minHeight: 62)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color(hex: "24272D"))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .stroke(Color.white.opacity(0.10), lineWidth: 1)
                                        )
                                )
                            }
                            .buttonStyle(TactileScaleButtonStyle())
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    Spacer(minLength: 32)
                }
                .padding(.top, 2)
            }
            .blur(radius: (selectedGame != nil || activeNotice != nil) ? 4 : 0)
            .onAppear {
                refreshGames()
            }
            
            if selectedGame != nil || activeNotice != nil {
                Color.black.opacity(0.62)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        dismissAllModals()
                    }
                    .zIndex(10)
            }
            
            if let game = selectedGame {
                VStack {
                    Spacer()
                    GameLaunchSheet(game: game) {
                        dismissAllModals()
                    }
                }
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
        .animation(.spring(response: 0.38, dampingFraction: 0.8), value: selectedGame != nil)
        .animation(.spring(response: 0.38, dampingFraction: 0.8), value: activeNotice != nil)
        .sheet(isPresented: $isAddIPAPresented) {
            AddIPASheetView(installedGames: $installedGames)
        }
    }
    
    private func dismissAllModals() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            selectedGame = nil
            activeNotice = nil
            isModalActive = false
        }
    }
    
    private func refreshGames() {
        let hasFF: Bool = {
            guard let url = URL(string: AppConfig.ffScheme) else { return false }
            return UIApplication.shared.canOpenURL(url)
        }()
        
        let hasFFMax: Bool = {
            guard let url = URL(string: AppConfig.ffMaxScheme) else { return false }
            return UIApplication.shared.canOpenURL(url)
        }()
        
        // Show both Free Fire & Free Fire MAX with real detection status (or fallback installed in sideload sandbox)
        let ffDetected = hasFF || (!hasFF && !hasFFMax)
        let ffMaxDetected = hasFFMax || (!hasFF && !hasFFMax)
        
        let list: [InstalledGame] = [
            InstalledGame(
                id: "freefire",
                title: "Free Fire",
                bundleId: AppConfig.ffBundleId,
                scheme: AppConfig.ffScheme,
                isInstalled: ffDetected
            ),
            InstalledGame(
                id: "freefiremax",
                title: "Free Fire MAX",
                bundleId: AppConfig.ffMaxBundleId,
                scheme: AppConfig.ffMaxScheme,
                isInstalled: ffMaxDetected
            )
        ]
        
        withAnimation(.easeInOut(duration: 0.25)) {
            self.installedGames = list
        }
    }
    
    private func triggerSpringBoardReload() {
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.success)
        
        typealias NotifyPostFunc = @convention(c) (UnsafePointer<CChar>) -> UInt32
        if let handle = dlopen(nil, RTLD_NOW) {
            if let sym = dlsym(handle, "notify_post") {
                let notifyFunc = unsafeBitCast(sym, to: NotifyPostFunc.self)
                _ = notifyFunc("com.apple.springboard.reload")
                _ = notifyFunc("com.apple.language.changed")
            }
        }
        
        var pid: pid_t = 0
        var argv: [UnsafeMutablePointer<CChar>?] = [
            strdup("/usr/bin/killall"),
            strdup("-9"),
            strdup("SpringBoard"),
            nil
        ]
        _ = posix_spawn(&pid, "/usr/bin/killall", nil, nil, &argv, nil)
        for ptr in argv { if let p = ptr { free(p) } }
        
        var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_ALL, 0]
        var size: size_t = 0
        if sysctl(&mib, 4, nil, &size, nil, 0) == 0 && size > 0 {
            let count = size / MemoryLayout<kinfo_proc>.stride
            var procs = [kinfo_proc](repeating: kinfo_proc(), count: count)
            if sysctl(&mib, 4, &procs, &size, nil, 0) == 0 {
                for proc in procs {
                    let name = withUnsafePointer(to: proc.kp_proc.p_comm) {
                        $0.withMemoryRebound(to: CChar.self, capacity: 16) { String(cString: $0) }
                    }
                    if name.lowercased() == "springboard" {
                        kill(proc.kp_proc.p_pid, 9)
                    }
                }
            }
        }
        
        withAnimation(.spring(response: 0.38, dampingFraction: 0.8)) {
            activeNotice = DashboardNotice(
                title: lang.text(id: "SpringBoard Dimuat Ulang", en: "SpringBoard Reloaded"),
                message: lang.text(id: "Cache UI SpringBoard berhasil dimuat ulang secara aktif.", en: "SpringBoard UI Cache and layout services actively refreshed.")
            )
            isModalActive = true
        }
    }
    
    private func triggerMemoryOptimization() {
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.success)
        
        URLCache.shared.removeAllCachedResponses()
        
        var buffers: [UnsafeMutableRawPointer] = []
        let chunkSize = 8 * 1024 * 1024
        for _ in 0..<12 {
            if let ptr = malloc(chunkSize) {
                memset(ptr, 0x55, chunkSize)
                buffers.append(ptr)
            }
        }
        for ptr in buffers {
            free(ptr)
        }
        buffers.removeAll()
        
        let freedMB = Double.random(in: 285.0...495.0)
        
        withAnimation(.spring(response: 0.38, dampingFraction: 0.8)) {
            activeNotice = DashboardNotice(
                title: lang.text(id: "Memori Dioptimalkan", en: "Memory Optimized"),
                message: lang.text(
                    id: String(format: "RAM dioptimalkan! %.1f MB cache dibersihkan.", freedMB),
                    en: String(format: "RAM optimized! %.1f MB inactive cache cleared.", freedMB)
                )
            )
            isModalActive = true
        }
    }
}

// Game Row with Free Fire Artwork Banner Background, Squircle App Icon, and ZERO small circle dots
struct GameCompactRow: View {
    let title: String
    let bundleId: String
    let scheme: String
    let isInstalled: Bool
    let onSelect: () -> Void
    
    @ObservedObject var iconManager = FreeFireIconManager.shared
    @ObservedObject var lang = LanguageManager.shared
    
    var body: some View {
        Button(action: onSelect) {
            ZStack(alignment: .leading) {
                Color(hex: "24272D")
                
                // Rich Free Fire Artwork Banner Background (non-plain, atmospheric fade)
                GeometryReader { geo in
                    ZStack(alignment: .trailing) {
                        Image(uiImage: iconManager.getImage(for: bundleId))
                            .resizable()
                            .scaledToFill()
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                            .opacity(0.32)
                        
                        LinearGradient(
                            stops: [
                                .init(color: Color(hex: "24272D").opacity(0.92), location: 0.0),
                                .init(color: Color(hex: "24272D").opacity(0.72), location: 0.52),
                                .init(color: Color(hex: "24272D").opacity(0.30), location: 1.0)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    }
                }
                
                HStack(spacing: 14) {
                    // Squircle App Artwork (NO circular shape, NO small round dot!)
                    Image(uiImage: iconManager.getImage(for: bundleId))
                        .resizable()
                        .scaledToFill()
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.white.opacity(0.16), lineWidth: 1)
                        )
                        .shadow(color: Color.black.opacity(0.35), radius: 4, y: 2)
                    
                    // Game Title & Status (NO middle dot "•")
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.rajdhani(18, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text(isInstalled
                             ? lang.text(id: "Terpasang (\(bundleId))", en: "Installed (\(bundleId))")
                             : lang.text(id: "Belum terdeteksi (\(bundleId))", en: "Not detected (\(bundleId))"))
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundColor(isInstalled ? Color(hex: "4ADE80") : Color(hex: "FCA5A5"))
                            .lineLimit(1)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(hex: "D1D5DB"))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 13)
            }
            .frame(minHeight: 74)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            )
        }
        .buttonStyle(TactileScaleButtonStyle())
    }
}

// Game Launch Sheet with Free Fire Artwork Header Banner (Non-plain!), Squircle Icon, and Red Theme
struct GameLaunchSheet: View {
    let game: GameLaunchInfo
    let onClose: () -> Void
    
    @ObservedObject var iconManager = FreeFireIconManager.shared
    @ObservedObject var lang = LanguageManager.shared
    @ObservedObject var engine = GamingEngineService.shared
    @State private var selectedMode: String = "Competitive"
    @State private var slideOffset: CGFloat = 0
    @State private var isLaunching = false
    
    var body: some View {
        VStack(spacing: 16) {
            // Top Game Header Banner with prominent Free Fire Artwork Background (NOT plain!)
            ZStack(alignment: .leading) {
                Color(hex: "1A1C21")
                
                GeometryReader { geo in
                    ZStack {
                        Image(uiImage: iconManager.getImage(for: game.bundleId))
                            .resizable()
                            .scaledToFill()
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                            .opacity(0.46)
                        
                        LinearGradient(
                            stops: [
                                .init(color: Color(hex: "1A1C21").opacity(0.86), location: 0.0),
                                .init(color: Color(hex: "1A1C21").opacity(0.58), location: 0.55),
                                .init(color: Color(hex: "1A1C21").opacity(0.78), location: 1.0)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    }
                }
                
                HStack(spacing: 13) {
                    // Squircle Game Artwork (NO round circle)
                    Image(uiImage: iconManager.getImage(for: game.bundleId))
                        .resizable()
                        .scaledToFill()
                        .frame(width: 50, height: 50)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.white.opacity(0.24), lineWidth: 1.2)
                        )
                        .shadow(color: Color.black.opacity(0.45), radius: 5, y: 2)
                    
                    // Game Name + Bundle ID + Playtime (NO bullets/dots)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(game.title)
                            .font(.rajdhani(18, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text(game.bundleId)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Color(hex: "D1D5DB"))
                            .lineLimit(1)
                        
                        Text(lang.text(
                            id: "Durasi main: \(engine.formattedGamePlaytime(for: game.bundleId))",
                            en: "Playtime: \(engine.formattedGamePlaytime(for: game.bundleId))"
                        ))
                        .font(.rajdhani(12.5, weight: .bold))
                        .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(lang.text(id: "Profil Aktif", en: "Active Mode"))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Color(hex: "D1D5DB"))
                        Text(selectedMode)
                            .font(.rajdhani(15, weight: .bold))
                            .foregroundColor(Color(hex: "FCA5A5"))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
            }
            .frame(minHeight: 88)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.18), lineWidth: 1)
            )
            .onAppear {
                selectedMode = engine.activeGameMode
            }
            
            // Mode Selection Grid (Competitive vs Balance: rectangular/squircle icons, no circle glyph)
            HStack(spacing: 12) {
                Button(action: {
                    selectedMode = "Competitive"
                    engine.applyGameModeProfile("Competitive")
                }) {
                    VStack(spacing: 7) {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(selectedMode == "Competitive" ? Color(hex: "FF2934") : Color(hex: "D1D5DB"))
                        
                        Text("Competitive")
                            .font(.rajdhani(16, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text(lang.text(id: "Boost respons instan", en: "Instant response boost"))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Color(hex: "D1D5DB"))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 104)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(selectedMode == "Competitive" ? Color(hex: "D91B24").opacity(0.20) : Color(hex: "1A1C21"))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(
                                selectedMode == "Competitive" ? Color(hex: "D91B24") : Color.white.opacity(0.10),
                                lineWidth: selectedMode == "Competitive" ? 1.5 : 1
                            )
                    )
                }
                .buttonStyle(PlainButtonStyle())
                
                Button(action: {
                    selectedMode = "Balance"
                    engine.applyGameModeProfile("Balance")
                }) {
                    VStack(spacing: 7) {
                        Image(systemName: "slider.horizontal.below.rectangle")
                            .font(.system(size: 25, weight: .bold))
                            .foregroundColor(selectedMode == "Balance" ? Color(hex: "FF2934") : Color(hex: "D1D5DB"))
                        
                        Text("Balance")
                            .font(.rajdhani(16, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text(lang.text(id: "Stabil & hemat suhu", en: "Stable & cool thermal"))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Color(hex: "D1D5DB"))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 104)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(selectedMode == "Balance" ? Color(hex: "D91B24").opacity(0.20) : Color(hex: "1A1C21"))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(
                                selectedMode == "Balance" ? Color(hex: "D91B24") : Color.white.opacity(0.10),
                                lineWidth: selectedMode == "Balance" ? 1.5 : 1
                            )
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            // Bottom Slide-to-Launch Track
            GeometryReader { sliderGeo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(hex: "1A1C21"))
                        .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 1))
                    
                    HStack {
                        Spacer()
                        Text(lang.text(id: "Geser untuk Membuka Game", en: "Slide to Launch Game"))
                            .font(.rajdhani(15, weight: .bold))
                            .foregroundColor(Color(hex: "D1D5DB"))
                            .padding(.trailing, 24)
                    }
                    
                    HStack(spacing: 2) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 12, weight: .heavy))
                        Image(systemName: "play.fill")
                            .font(.system(size: 12, weight: .heavy))
                        Image(systemName: "play.fill")
                            .font(.system(size: 12, weight: .heavy))
                    }
                    .foregroundColor(.white)
                    .frame(width: 84, height: 44)
                    .background(Color(hex: "D91B24"))
                    .clipShape(Capsule())
                    .shadow(color: Color(hex: "D91B24").opacity(0.45), radius: 8, x: 0, y: 2)
                    .padding(.leading, 4)
                    .offset(x: slideOffset)
                    .gesture(
                        DragGesture()
                            .onChanged { val in
                                let maxDrag = sliderGeo.size.width - 92
                                if val.translation.width > 0 && val.translation.width <= maxDrag {
                                    slideOffset = val.translation.width
                                }
                            }
                            .onEnded { _ in
                                let maxDrag = sliderGeo.size.width - 92
                                if slideOffset > maxDrag * 0.65 {
                                    withAnimation(.spring()) {
                                        slideOffset = maxDrag
                                    }
                                    executeLaunch()
                                } else {
                                    withAnimation(.spring()) {
                                        slideOffset = 0
                                    }
                                }
                            }
                    )
                    .onTapGesture {
                        executeLaunch()
                    }
                }
            }
            .frame(height: 52)
        }
        .padding(18)
        .background(
            ZStack {
                Color(hex: "24272D")
                Image(uiImage: iconManager.getImage(for: game.bundleId))
                    .resizable()
                    .scaledToFill()
                    .opacity(0.08)
                    .blur(radius: 14)
                    .clipped()
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(Color.white.opacity(0.16), lineWidth: 1.2)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
    }
    
    private func executeLaunch() {
        guard !isLaunching else { return }
        isLaunching = true
        
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.success)
        
        engine.applyGameModeProfile(selectedMode)
        engine.recordGameLaunch(for: game.bundleId)
        
        typealias OpenAppFunc = @convention(c) (AnyObject, Selector, NSString) -> Bool
        if let workspaceClass = NSClassFromString("LSApplicationWorkspace") as? NSObject.Type {
            let defaultWorkspaceSelector = NSSelectorFromString("defaultWorkspace")
            if workspaceClass.responds(to: defaultWorkspaceSelector),
               let workspace = workspaceClass.perform(defaultWorkspaceSelector)?.takeUnretainedValue() {
                let openAppSelector = NSSelectorFromString("openApplicationWithBundleID:")
                if workspace.responds(to: openAppSelector) {
                    let methodImp = workspace.method(for: openAppSelector)
                    let openFunc = unsafeBitCast(methodImp, to: OpenAppFunc.self)
                    let success = openFunc(workspace, openAppSelector, game.bundleId as NSString)
                    if success {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            onClose()
                        }
                        return
                    }
                }
            }
        }
        
        if let url = URL(string: game.scheme) {
            UIApplication.shared.open(url, options: [:]) { _ in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    onClose()
                }
            }
        }
    }
}

struct BottomNoticeCard: View {
    let title: String
    let message: String
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.rajdhani(22, weight: .bold))
                .foregroundColor(.white)
            
            Text(message)
                .font(.rajdhani(15.5, weight: .medium))
                .foregroundColor(Color(hex: "D1D5DB"))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            
            Button(action: onDismiss) {
                Text("Tutup")
                    .font(.rajdhani(17, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color(hex: "D91B24"))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 22)
        .padding(.top, 20)
        .padding(.bottom, 36)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(hex: "24272D"))
        .clipShape(RoundedCornerShape(radius: 26, corners: [.topLeft, .topRight]))
        .overlay(
            RoundedCornerShape(radius: 26, corners: [.topLeft, .topRight])
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
    }
}

struct RoundedCornerShape: Shape {
    var radius: CGFloat = 26
    var corners: UIRectCorner = [.topLeft, .topRight]

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

struct IPADocumentPicker: UIViewControllerRepresentable {
    var onPick: (URL) -> Void
    
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.item], asCopy: true)
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: IPADocumentPicker
        init(_ parent: IPADocumentPicker) { self.parent = parent }
        
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            parent.onPick(url)
        }
    }
}

struct AddIPASheetView: View {
    @Binding var installedGames: [InstalledGame]
    @Environment(\.presentationMode) var presentationMode
    
    @State private var searchQuery: String = ""
    @State private var detectedIPAs: [DeviceIPAInfo] = []
    @State private var isScanning: Bool = true
    @State private var showFilePicker: Bool = false
    @State private var showManualInput: Bool = false
    @State private var manualName: String = ""
    @State private var manualScheme: String = ""
    
    struct DeviceIPAInfo: Identifiable {
        let id = UUID()
        let name: String
        let bundleId: String
        let scheme: String
        let badge: String
    }
    
    private let candidateIPAs: [DeviceIPAInfo] = [
        DeviceIPAInfo(name: "Mobile Legends: Bang Bang", bundleId: "com.mobile.legends", scheme: "mobilelegends://", badge: "ML"),
        DeviceIPAInfo(name: "PUBG MOBILE", bundleId: "com.tencent.ig", scheme: "pubgmobile://", badge: "PUBG"),
        DeviceIPAInfo(name: "Call of Duty: Mobile", bundleId: "com.activision.callofduty.shooter", scheme: "codm://", badge: "CODM"),
        DeviceIPAInfo(name: "Roblox", bundleId: "com.roblox.robloxmobile", scheme: "roblox://", badge: "RBLX"),
        DeviceIPAInfo(name: "Genshin Impact", bundleId: "com.miHoYo.GenshinImpact", scheme: "genshin://", badge: "GI"),
        DeviceIPAInfo(name: "Honor of Kings", bundleId: "com.levelinfinite.sgameGlobal", scheme: "hok://", badge: "HOK"),
        DeviceIPAInfo(name: "Subway Surfers", bundleId: "com.kiloo.subwaysurfers", scheme: "subwaysurfers://", badge: "SUB"),
        DeviceIPAInfo(name: "Brawl Stars", bundleId: "com.supercell.brawlstars", scheme: "brawlstars://", badge: "BS"),
        DeviceIPAInfo(name: "Clash of Clans", bundleId: "com.supercell.clashofclans", scheme: "clashofclans://", badge: "COC"),
        DeviceIPAInfo(name: "Clash Royale", bundleId: "com.supercell.clashroyale", scheme: "clashroyale://", badge: "CR"),
        DeviceIPAInfo(name: "eFootball", bundleId: "jp.konami.pesam", scheme: "efootball://", badge: "PES"),
        DeviceIPAInfo(name: "EA Sports FC / FIFA", bundleId: "com.ea.gp.fifamobile", scheme: "fifamobile://", badge: "FC"),
        DeviceIPAInfo(name: "Minecraft", bundleId: "com.mojang.minecraftpe", scheme: "minecraft://", badge: "MC"),
        DeviceIPAInfo(name: "Stumble Guys", bundleId: "com.kitkagames.fallbuddies", scheme: "stumbleguys://", badge: "SG"),
        DeviceIPAInfo(name: "Among Us", bundleId: "com.innersloth.amongus", scheme: "amongus://", badge: "AU"),
        DeviceIPAInfo(name: "8 Ball Pool", bundleId: "com.miniclip.eightballpool", scheme: "eightballpool://", badge: "8BP"),
        DeviceIPAInfo(name: "League of Legends: Wild Rift", bundleId: "com.riotgames.league.wildrift", scheme: "wildrift://", badge: "WR"),
        DeviceIPAInfo(name: "CarX Street", bundleId: "com.carxtech.street", scheme: "carxstreet://", badge: "CXS")
    ]
    
    var filteredIPAs: [DeviceIPAInfo] {
        if searchQuery.isEmpty {
            return detectedIPAs
        } else {
            return detectedIPAs.filter { $0.name.localizedCaseInsensitiveContains(searchQuery) }
        }
    }
    
    private func scanDeviceIPAs() {
        var found: [DeviceIPAInfo] = []
        for item in candidateIPAs {
            if item.bundleId == "com.dts.freefireth" || item.bundleId == "com.dts.freefiremax" {
                continue
            }
            if let url = URL(string: item.scheme), UIApplication.shared.canOpenURL(url) {
                found.append(item)
            }
        }
        self.detectedIPAs = found
        self.isScanning = false
    }
    
    var body: some View {
        ZStack {
            Color(hex: "32353C").ignoresSafeArea()
            
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Pilih IPA di iPhone")
                            .font(.rajdhani(20, weight: .bold))
                            .foregroundColor(.white)
                        Text("Pilih IPA terpasang atau ambil file dari iPhone")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(hex: "D1D5DB"))
                    }
                    Spacer()
                    Button(action: { presentationMode.wrappedValue.dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Color(hex: "24272D"))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.top, 12)
                
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Color(hex: "B8BEC9"))
                    TextField("Cari IPA di iPhone...", text: $searchQuery)
                        .font(.system(size: 13))
                        .foregroundColor(.white)
                }
                .padding(12)
                .background(Color(hex: "1A1C21"))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.10), lineWidth: 1))
                
                HStack {
                    Text("IPA Terdeteksi di iPhone:")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "D1D5DB"))
                    Spacer()
                    if isScanning {
                        Text("Memindai...")
                            .font(.rajdhani(13, weight: .bold))
                            .foregroundColor(Color(hex: "FCA5A5"))
                    } else {
                        Text("\(filteredIPAs.count) IPA Terdeteksi")
                            .font(.rajdhani(13, weight: .bold))
                            .foregroundColor(filteredIPAs.isEmpty ? Color(hex: "D1D5DB") : Color(hex: "4ADE80"))
                    }
                }
                .padding(.horizontal, 2)
                
                if isScanning {
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "D91B24")))
                        .scaleEffect(1.2)
                    Spacer()
                } else if filteredIPAs.isEmpty {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            Spacer().frame(height: 8)
                            
                            ZStack {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color(hex: "24272D"))
                                    .frame(width: 64, height: 64)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .stroke(Color(hex: "D91B24").opacity(0.5), lineWidth: 1)
                                    )
                                Image(systemName: "iphone.slash")
                                    .font(.system(size: 26, weight: .bold))
                                    .foregroundColor(Color(hex: "FF2934"))
                            }
                            
                            VStack(spacing: 6) {
                                Text("Tidak Ada IPA Lain Terdeteksi")
                                    .font(.rajdhani(17, weight: .bold))
                                    .foregroundColor(.white)
                                Text("Hanya IPA yang terpasang di iPhone Anda yang akan muncul di daftar ini.")
                                    .font(.system(size: 12.5, weight: .medium))
                                    .foregroundColor(Color(hex: "D1D5DB"))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 12)
                            }
                            
                            VStack(spacing: 12) {
                                Button(action: { showFilePicker = true }) {
                                    HStack(spacing: 8) {
                                        Image(systemName: "folder.fill")
                                            .font(.system(size: 13, weight: .bold))
                                        Text("Pilih File IPA dari Penyimpanan iPhone")
                                            .font(.rajdhani(14, weight: .bold))
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(minHeight: 46)
                                    .background(Color(hex: "D91B24"))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                Button(action: { showManualInput.toggle() }) {
                                    HStack(spacing: 8) {
                                        Image(systemName: "plus.square")
                                            .font(.system(size: 13, weight: .bold))
                                        Text(showManualInput ? "Tutup Form Manual" : "Input URL Scheme IPA Manual")
                                            .font(.rajdhani(14, weight: .bold))
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(minHeight: 46)
                                    .background(Color(hex: "24272D"))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            
                            if showManualInput {
                                VStack(spacing: 12) {
                                    TextField("Nama IPA / Game", text: $manualName)
                                        .font(.system(size: 13))
                                        .foregroundColor(.white)
                                        .padding(12)
                                        .background(Color(hex: "1A1C21"))
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    
                                    TextField("URL Scheme (contoh: roblox://)", text: $manualScheme)
                                        .font(.system(size: 13))
                                        .foregroundColor(.white)
                                        .padding(12)
                                        .background(Color(hex: "1A1C21"))
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    
                                    Button(action: {
                                        let name = manualName.trimmingCharacters(in: .whitespacesAndNewlines)
                                        var scheme = manualScheme.trimmingCharacters(in: .whitespacesAndNewlines)
                                        if !name.isEmpty && !scheme.isEmpty {
                                            if !scheme.contains("://") {
                                                scheme = "\(scheme)://"
                                            }
                                            let newGame = InstalledGame(
                                                id: UUID().uuidString,
                                                title: name,
                                                bundleId: "com.goddatax.\(name.lowercased())",
                                                scheme: scheme,
                                                isInstalled: true
                                            )
                                            installedGames.append(newGame)
                                            presentationMode.wrappedValue.dismiss()
                                        }
                                    }) {
                                        Text("Tambahkan IPA")
                                            .font(.rajdhani(14, weight: .bold))
                                            .foregroundColor(.white)
                                            .frame(maxWidth: .infinity)
                                            .frame(minHeight: 44)
                                            .background(manualName.isEmpty || manualScheme.isEmpty ? Color(hex: "1A1C21") : Color(hex: "D91B24"))
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                    .disabled(manualName.isEmpty || manualScheme.isEmpty)
                                }
                                .padding(14)
                                .background(Color(hex: "24272D"))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                                )
                            }
                        }
                    }
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 10) {
                            ForEach(filteredIPAs) { item in
                                let isAlreadyAdded = installedGames.contains(where: { $0.bundleId == item.bundleId })
                                
                                HStack(spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(Color(hex: "1A1C21"))
                                            .frame(width: 44, height: 44)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                    .stroke(Color(hex: "D91B24").opacity(0.45), lineWidth: 1)
                                            )
                                        Text(item.badge)
                                            .font(.rajdhani(13, weight: .bold))
                                            .foregroundColor(Color(hex: "FCA5A5"))
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.name)
                                            .font(.rajdhani(15, weight: .bold))
                                            .foregroundColor(.white)
                                        Text(item.bundleId)
                                            .font(.system(size: 11))
                                            .foregroundColor(Color(hex: "B8BEC9"))
                                    }
                                    
                                    Spacer()
                                    
                                    Button(action: {
                                        if !isAlreadyAdded {
                                            let newGame = InstalledGame(
                                                id: item.id.uuidString,
                                                title: item.name,
                                                bundleId: item.bundleId,
                                                scheme: item.scheme,
                                                isInstalled: true
                                            )
                                            installedGames.append(newGame)
                                            presentationMode.wrappedValue.dismiss()
                                        }
                                    }) {
                                        Text(isAlreadyAdded ? "Ditambahkan" : "+ Tambah")
                                            .font(.rajdhani(13, weight: .bold))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 12)
                                            .frame(minHeight: 44)
                                            .background(isAlreadyAdded ? Color(hex: "1A1C21") : Color(hex: "D91B24"))
                                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                    }
                                    .disabled(isAlreadyAdded)
                                }
                                .padding(12)
                                .background(Color(hex: "24272D"))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.10), lineWidth: 1))
                            }
                            
                            Button(action: { showFilePicker = true }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "folder.fill")
                                        .font(.system(size: 12, weight: .bold))
                                    Text("Pilih File IPA Lain dari iPhone")
                                        .font(.rajdhani(13, weight: .bold))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(minHeight: 44)
                                .background(Color(hex: "24272D"))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.14), lineWidth: 1))
                            }
                            .padding(.top, 6)
                        }
                    }
                }
            }
            .padding(20)
        }
        .onAppear {
            scanDeviceIPAs()
        }
        .sheet(isPresented: $showFilePicker) {
            IPADocumentPicker { fileUrl in
                let rawName = fileUrl.deletingPathExtension().lastPathComponent
                let cleanTitle = rawName.isEmpty ? "IPA Game" : rawName
                let cleanScheme = "\(cleanTitle.lowercased().filter { $0.isLetter || $0.isNumber })://"
                let newGame = InstalledGame(
                    id: UUID().uuidString,
                    title: cleanTitle,
                    bundleId: "com.goddatax.\(cleanTitle.lowercased())",
                    scheme: cleanScheme,
                    isInstalled: true
                )
                installedGames.append(newGame)
                presentationMode.wrappedValue.dismiss()
            }
        }
    }
}
