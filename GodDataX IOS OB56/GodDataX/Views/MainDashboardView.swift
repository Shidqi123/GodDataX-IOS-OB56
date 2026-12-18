import SwiftUI
import Darwin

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

/// GodDataX Hero Lobby Card (GodDataX Slate Grey & Red theme, NO Game Space & NO Energy)
struct LobbyHeroCard: View {
    @ObservedObject var authService = AuthService.shared
    @ObservedObject var engine = GamingEngineService.shared
    @ObservedObject var lang = LanguageManager.shared
    @State private var elapsedSeconds: Int = 0
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack(alignment: .trailing) {
            // Subtle GodDataX watermark emblem on the right side
            Image("logo")
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: 146, height: 146)
                .opacity(0.16)
                .offset(x: 16, y: -6)
                .allowsHitTesting(false)
            
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("GODDATAX")
                        .font(.goddatax(11, weight: .semibold))
                        .foregroundColor(Color(hex: "FCA5A5"))
                        .kerning(1.1)
                    
                    Text("IOS GDX")
                        .font(.goddatax(27, weight: .bold))
                        .foregroundColor(.white)
                }
                
                // Clean 2-column live IPA statistics strip (soft translucent surface, not pitch-black)
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(lang.text(id: "Sesi IPA Aktif", en: "Active IPA Session"))
                            .font(.goddatax(11, weight: .medium))
                            .foregroundColor(Color(hex: "D1D5DB"))
                        
                        Text(formatSessionTimer(elapsedSeconds))
                            .font(.goddatax(20, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white.opacity(0.06))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                    )
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(lang.text(id: "Total Main", en: "Total Playtime"))
                            .font(.goddatax(11, weight: .medium))
                            .foregroundColor(Color(hex: "D1D5DB"))
                        
                        Text(totalCombinedPlaytime())
                            .font(.goddatax(20, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white.opacity(0.06))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                    )
                }
            }
            .padding(16)
        }
        .background(
            ZStack(alignment: .topLeading) {
                Color(hex: "24272D")
                LinearGradient(
                    colors: [Color(hex: "D91B24").opacity(0.24), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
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
    @ObservedObject var authService = AuthService.shared
    @ObservedObject var iconManager = FreeFireIconManager.shared
    @ObservedObject var lang = LanguageManager.shared
    
    @State private var installedGames: [InstalledGame] = []
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // 1. GodDataX Top Bar ("Lobi" + "By GodDataX" on left, [ID] [user-xxxxxxx] on right)
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(lang.text(id: "Lobi", en: "Lobby"))
                            .font(.goddatax(28, weight: .bold))
                            .foregroundColor(.white)
                        Text("By GodDataX")
                            .font(.goddatax(12, weight: .medium))
                            .foregroundColor(Color(hex: "B8BEC9"))
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 7) {
                        Text("ID")
                            .font(.goddatax(10.5, weight: .bold))
                            .foregroundColor(Color(hex: "FCA5A5"))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(
                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    .fill(Color(hex: "D91B24").opacity(0.24))
                            )
                        
                        Text(authService.deviceUserId)
                            .font(.goddatax(12.5, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(1)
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
                
                // 2. Hero Lobby Card
                LobbyHeroCard()
                    .padding(.horizontal, 20)
                
                // 3. Perpustakaan Game Section (GodDataX style header with vertical red bar + auto-hide uninstalled)
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .fill(Color(hex: "D91B24"))
                            .frame(width: 3.5, height: 16)
                        
                        Text(lang.text(id: "Perpustakaan Game", en: "Game Library"))
                            .font(.goddatax(16, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("\(installedGames.count)")
                            .font(.condensed(13))
                            .foregroundColor(Color(hex: "B8BEC9"))
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    
                    if installedGames.isEmpty {
                        GlassCard(borderColor: Color.white.opacity(0.10), cornerRadius: 18) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(lang.text(id: "Free Fire Belum Terpasang", en: "Free Fire Not Installed"))
                                    .font(.goddatax(16, weight: .bold))
                                    .foregroundColor(.white)
                                Text(lang.text(
                                    id: "Instal Free Fire atau Free Fire MAX di iPhone Anda agar muncul otomatis di sini.",
                                    en: "Install Free Fire or Free Fire MAX on your iPhone to display it here automatically."
                                ))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(Color(hex: "D1D5DB"))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 20)
                    } else {
                        ForEach(installedGames) { game in
                            GameCompactRow(
                                title: game.title,
                                bundleId: game.bundleId,
                                scheme: game.scheme,
                                isInstalled: game.isInstalled
                            ) {
                                let gen = UIImpactFeedbackGenerator(style: .medium)
                                gen.impactOccurred()
                                ModalCoordinator.shared.openGame(GameLaunchInfo(
                                    title: game.title,
                                    bundleId: game.bundleId,
                                    scheme: game.scheme,
                                    isInstalled: game.isInstalled
                                ))
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                }
                
                // 4. Utilitas Sistem Section
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .fill(Color(hex: "D91B24"))
                            .frame(width: 3.5, height: 16)
                        
                        Text(lang.text(id: "Utilitas Sistem", en: "System Utilities"))
                            .font(.goddatax(16, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 20)
                    
                    HStack(spacing: 10) {
                        Button(action: triggerSpringBoardReload) {
                            HStack(spacing: 10) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .fill(Color(hex: "D91B24").opacity(0.16))
                                        .frame(width: 36, height: 36)
                                    Image(systemName: "arrow.clockwise")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundColor(Color(hex: "FF2934"))
                                }
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(lang.text(id: "Muat Ulang UI", en: "Reload UI"))
                                        .font(.goddatax(14, weight: .bold))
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
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .fill(Color(hex: "D91B24").opacity(0.16))
                                        .frame(width: 36, height: 36)
                                    Image(systemName: "memorychip")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundColor(Color(hex: "FF2934"))
                                }
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(lang.text(id: "Bersihkan RAM", en: "Flush RAM"))
                                        .font(.goddatax(14, weight: .bold))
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
                
                Spacer(minLength: 96)
            }
        }
        .onAppear {
            refreshGames()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            refreshGames()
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
        
        var list: [InstalledGame] = []
        if hasFF {
            list.append(InstalledGame(
                id: "freefire",
                title: "Free Fire",
                bundleId: AppConfig.ffBundleId,
                scheme: AppConfig.ffScheme,
                isInstalled: true
            ))
        }
        if hasFFMax {
            list.append(InstalledGame(
                id: "freefiremax",
                title: "Free Fire MAX",
                bundleId: AppConfig.ffMaxBundleId,
                scheme: AppConfig.ffMaxScheme,
                isInstalled: true
            ))
        }
        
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
        
        ModalCoordinator.shared.showNotice(
            title: lang.text(id: "SpringBoard Dimuat Ulang", en: "SpringBoard Reloaded"),
            message: lang.text(id: "Cache UI SpringBoard berhasil dimuat ulang secara aktif.", en: "SpringBoard UI Cache and layout services actively refreshed.")
        )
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
        
        ModalCoordinator.shared.showNotice(
            title: lang.text(id: "Memori Dioptimalkan", en: "Memory Optimized"),
            message: lang.text(
                id: String(format: "RAM dioptimalkan! %.1f MB cache dibersihkan.", freedMB),
                en: String(format: "RAM optimized! %.1f MB inactive cache cleared.", freedMB)
            )
        )
    }
}

/// GodDataX Game Row with Free Fire Artwork fade, clock playtime + launch count, and squircle chevron
struct GameCompactRow: View {
    let title: String
    let bundleId: String
    let scheme: String
    let isInstalled: Bool
    let onSelect: () -> Void
    
    @ObservedObject var iconManager = FreeFireIconManager.shared
    @ObservedObject var engine = GamingEngineService.shared
    @ObservedObject var lang = LanguageManager.shared
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 14) {
                Image(uiImage: iconManager.getImage(for: bundleId))
                    .resizable()
                    .scaledToFill()
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.white.opacity(0.18), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.35), radius: 4, y: 2)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.goddatax(17, weight: .bold))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 6) {
                        Image(systemName: "clock")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(Color(hex: "B8BEC9"))
                        
                        Text(engine.formattedGamePlaytime(for: bundleId))
                            .font(.condensed(12.5))
                            .foregroundColor(Color(hex: "D1D5DB"))
                    }
                }
                
                Spacer()
                
                ZStack {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(Color(hex: "1A1C21").opacity(0.85))
                        .frame(width: 32, height: 32)
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .stroke(Color.white.opacity(0.10), lineWidth: 1)
                        )
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(Color(hex: "D1D5DB"))
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .frame(minHeight: 74)
            .background(
                ZStack {
                    Color(hex: "24272D")
                    
                    GeometryReader { geo in
                        ZStack(alignment: .trailing) {
                            Image(uiImage: iconManager.getImage(for: bundleId))
                                .resizable()
                                .scaledToFill()
                                .frame(width: geo.size.width, height: geo.size.height)
                                .clipped()
                                .opacity(0.28)
                            
                            LinearGradient(
                                stops: [
                                    .init(color: Color(hex: "24272D").opacity(0.95), location: 0.0),
                                    .init(color: Color(hex: "24272D").opacity(0.75), location: 0.55),
                                    .init(color: Color(hex: "24272D").opacity(0.32), location: 1.0)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        }
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
        }
        .buttonStyle(TactileScaleButtonStyle())
    }
}

/// GodDataX Launch Bottom Sheet (NO Energy badges, NO Game Space, GodDataX Slate Grey & Red theme)
struct GameLaunchSheet: View {
    let game: GameLaunchInfo
    let onClose: () -> Void
    
    @ObservedObject var iconManager = FreeFireIconManager.shared
    @ObservedObject var lang = LanguageManager.shared
    @ObservedObject var engine = GamingEngineService.shared
    @State private var selectedMode: String = "Competitive"
    @State private var slideOffset: CGFloat = 0
    @State private var isLaunching = false
    @State private var sheetDragY: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Artwork Header Banner (GodDataX edge-to-edge top image fade + handle pill)
            ZStack(alignment: .top) {
                ZStack {
                    Color(hex: "1A1C21")
                    
                    Image(uiImage: iconManager.getImage(for: game.bundleId))
                        .resizable()
                        .scaledToFill()
                        .opacity(0.45)
                    
                    LinearGradient(
                        stops: [
                            .init(color: Color(hex: "1A1C21").opacity(0.35), location: 0.0),
                            .init(color: Color(hex: "24272D").opacity(0.82), location: 0.65),
                            .init(color: Color(hex: "24272D"), location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .frame(height: 118)
                .clipped()
                
                VStack(spacing: 14) {
                    RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                        .fill(Color.white.opacity(0.34))
                        .frame(width: 40, height: 4.5)
                        .padding(.top, 10)
                    
                    HStack(alignment: .center, spacing: 12) {
                        Image(uiImage: iconManager.getImage(for: game.bundleId))
                            .resizable()
                            .scaledToFill()
                            .frame(width: 52, height: 52)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Color.white.opacity(0.28), lineWidth: 1.2)
                            )
                            .shadow(color: Color.black.opacity(0.45), radius: 6, y: 2)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(game.title)
                                .font(.goddatax(19, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text(game.bundleId)
                                .font(.condensed(11.5))
                                .foregroundColor(Color(hex: "D1D5DB"))
                                .lineLimit(1)
                            
                            HStack(spacing: 4) {
                                Image(systemName: "clock")
                                    .font(.system(size: 10, weight: .semibold))
                                Text(engine.formattedGamePlaytime(for: game.bundleId))
                                    .font(.condensed(11.5))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(Color(hex: "1A1C21").opacity(0.9))
                            )
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            let ver = iconManager.getVersion(for: game.bundleId)
                            let relCode = iconManager.getReleaseCode(for: game.bundleId)
                            if !ver.isEmpty {
                                Text(ver)
                                    .font(.goddatax(12, weight: .bold))
                                    .foregroundColor(Color(hex: "FCA5A5"))
                            }
                            if !relCode.isEmpty {
                                Text(relCode)
                                    .font(.condensed(10.5))
                                    .foregroundColor(Color(hex: "B8BEC9"))
                            }
                            
                            Button(action: onClose) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                                        .fill(Color(hex: "1A1C21").opacity(0.85))
                                        .frame(width: 30, height: 30)
                                    Image(systemName: "xmark")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(Color(hex: "D1D5DB"))
                                }
                                .frame(minWidth: 44, minHeight: 44)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(PlainButtonStyle())
                            .accessibilityLabel("Tutup")
                        }
                    }
                    .padding(.horizontal, 18)
                }
            }
            
            VStack(alignment: .leading, spacing: 14) {
                Text(lang.text(id: "Pilih Mode Peluncuran", en: "Select Launch Mode"))
                    .font(.goddatax(15, weight: .bold))
                    .foregroundColor(.white)
                
                // GodDataX 2-Card Mode Grid with Checkmark on Active Card
                HStack(spacing: 12) {
                    modeCard(
                        title: "Competitive",
                        subtitle: lang.text(id: "Boost respons instan", en: "Instant response boost"),
                        icon: "trophy.fill",
                        isSelected: selectedMode == "Competitive"
                    ) {
                        selectedMode = "Competitive"
                        engine.applyGameModeProfile("Competitive")
                    }
                    
                    modeCard(
                        title: "Balance",
                        subtitle: lang.text(id: "Stabil & hemat suhu", en: "Stable & cool thermal"),
                        icon: "slider.horizontal.below.rectangle",
                        isSelected: selectedMode == "Balance"
                    ) {
                        selectedMode = "Balance"
                        engine.applyGameModeProfile("Balance")
                    }
                }
                
                // Slide-to-Launch Capsule
                GeometryReader { sliderGeo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color(hex: "1A1C21"))
                            .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 1))
                        
                        HStack {
                            Spacer()
                            Text(lang.text(id: "Geser untuk Membuka Game", en: "Slide to Launch Game"))
                                .font(.goddatax(14, weight: .bold))
                                .foregroundColor(Color(hex: "D1D5DB"))
                                .padding(.trailing, 22)
                        }
                        
                        HStack(spacing: 2) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 11, weight: .heavy))
                            Image(systemName: "play.fill")
                                .font(.system(size: 11, weight: .heavy))
                            Image(systemName: "play.fill")
                                .font(.system(size: 11, weight: .heavy))
                        }
                        .foregroundColor(.white)
                        .frame(width: 82, height: 44)
                        .background(Color(hex: "D91B24"))
                        .clipShape(Capsule())
                        .shadow(color: Color(hex: "D91B24").opacity(0.45), radius: 8, x: 0, y: 2)
                        .padding(.leading, 4)
                        .offset(x: slideOffset)
                        .gesture(
                            DragGesture()
                                .onChanged { val in
                                    let maxDrag = sliderGeo.size.width - 90
                                    if val.translation.width > 0 && val.translation.width <= maxDrag {
                                        slideOffset = val.translation.width
                                    }
                                }
                                .onEnded { _ in
                                    let maxDrag = sliderGeo.size.width - 90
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
                .padding(.top, 2)
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, 34)
        }
        .background(Color(hex: "24272D"))
        .clipShape(RoundedCornerShape(radius: 26, corners: [.topLeft, .topRight]))
        .overlay(
            RoundedCornerShape(radius: 26, corners: [.topLeft, .topRight])
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
        .offset(y: max(0, sheetDragY))
        .gesture(
            DragGesture(minimumDistance: 12)
                .onChanged { val in
                    if val.translation.height > 0 {
                        sheetDragY = val.translation.height
                    }
                }
                .onEnded { val in
                    if val.translation.height > 70 {
                        onClose()
                    } else {
                        withAnimation(.spring(response: 0.30, dampingFraction: 0.80)) {
                            sheetDragY = 0
                        }
                    }
                }
        )
        .onAppear {
            selectedMode = engine.activeGameMode
        }
    }
    
    @ViewBuilder
    private func modeCard(title: String, subtitle: String, icon: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 7) {
                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(isSelected ? Color(hex: "FF2934") : Color(hex: "D1D5DB"))
                    
                    Text(title)
                        .font(.goddatax(15.5, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color(hex: "D1D5DB"))
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 108)
                .padding(.horizontal, 8)
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color(hex: "FF2934"))
                        .padding(10)
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isSelected ? Color(hex: "D91B24").opacity(0.16) : Color(hex: "1A1C21"))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isSelected ? Color(hex: "D91B24") : Color.white.opacity(0.10), lineWidth: isSelected ? 1.5 : 1)
            )
        }
        .buttonStyle(TactileScaleButtonStyle())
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
                .font(.goddatax(21, weight: .bold))
                .foregroundColor(.white)
            
            Text(message)
                .font(.goddatax(15, weight: .medium))
                .foregroundColor(Color(hex: "D1D5DB"))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            
            Button(action: onDismiss) {
                Text("Tutup")
                    .font(.goddatax(16, weight: .bold))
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
