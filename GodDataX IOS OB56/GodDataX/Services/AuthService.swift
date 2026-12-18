import SwiftUI
import Combine
import Security

class AuthService: ObservableObject {
    static let shared = AuthService()
    
    @Published var isAuthenticated: Bool = false
    @Published var currentKey: String = ""
    @Published var hwid: String = ""
    @Published var deviceUserId: String = ""
    @Published var expiryDateString: String = AuthService.getOB56CountdownString()
    @Published var errorMessage: String?
    @Published var isVerifying: Bool = false
    @Published var isOB57Expired: Bool = false
    public let sessionStartTime = Date()
    
    // Encrypted Firebase Realtime Database URL (XOR 0x5A) - string tidak terbaca di binary
    private static let encryptedDBURL: [UInt8] = [
        50, 46, 46, 42, 41, 96, 117, 117, 61, 53, 62, 62, 59, 46, 59, 34, 119, 51, 53, 41, 119, 62, 63, 60, 59, 47, 54, 46, 119, 40, 46, 62, 56, 116, 60, 51, 40, 63, 56, 59, 41, 63, 51, 53, 116, 57, 53, 55
    ]
    
    var firebaseDatabaseURL: String {
        return SecurityShield.decrypt(bytes: Self.encryptedDBURL, key: 0x5A)
    }
    
    // Offline pre-approved keys list (Disimpan dalam bentuk SHA-256 Hash - tidak bisa di-crack dari binary)
    private let validKeyHashes: Set<String> = [
        "dd317b098a4ef1b9685beaa30b26138b8a8487486243b2fa79a69b623c2b2ab9", // SAIKUTO
        "03aff1adbf9a43955a94ff4ba558e2186d6ad238e5fd4328df2baa4ef749c8ce", // SAIFREE
        "08eaa74f361516ef950fc2a7263d99fc2a3f624849b0a6cd3301c02f5f5db7e6", // OBSIDIAN
        "cde2d69a8d002dc8c6d44776f5c2c114f6d0d5454c47f520fd24b27349998669", // PIPCOV
        "44142f4822e4c64ea97cdc6881df740d25a3ee8ededd3e05e40e9ac46e9649c4", // CLASSMAP
        "13d6e50bff60038200b200d0a0a6bb26a2f6ceb9c2ee78c44797efc4601f1645", // SAIFREE2024
        "ad912e495db1b540788db9798fe0482b5ff88b48ba9f1de14d1f1a7e9e211823", // VIPACCESS
        "10412dbed2b6f4b0848579d9c9e694a5dc6042b47e7c2ed3b2a698d4c8b0d9e1", // LIFETIME
        "6f5208a8c95e88f8d94a3c139b50bd820573b31ae170ea3b09ae37f9ef4aa4fd", // KUT0123
        "5c0f05f48afac9265fc663ca66c5a6567e7b575cbcc9af71443984f9a10a8f44", // OB55VIP
        "cf5417cbbbf33372ce83118e3819c3c71558b962bdce9cfba605468e596a296c", // OB55GODDATAX
        "7d9267984f3abd8d69ded1ed8fa5a538a115792cd3ca32764c7833fe813b2eb1", // OB56VIP
        "f151d30e9f55f5431942ead3929472930ca0f0f56e8e4a76b96f968c5202414f", // OB56GODDATAX
        "3045acd5deb43a5f1e1b6203af33fadd8b1b0d94d4fa14eadbd161c4b29fac6e", // IOSVIP
        "62e5c564e0c7d997500a36cff5847d247dbb8c9bfbf5768b3618311f37acea57", // GDX-IOS-02
        "38a5e43cfb07b85c3d4758c845c25242d9435dbfaee651ca4ebc97ef0c5d1c6a"  // GDX-IOS-01
    ]
    
    private let authKeyStorage = "goddatax_saved_license"
    private let hwidStorage = "goddatax_device_hwid"
    private let deviceUserStorage = "goddatax_device_user_id"
    
    static func getOB56CountdownString(dayLabel: String = "Hari") -> String {
        let calendar = Calendar.current
        var comps = DateComponents()
        comps.year = 2027
        comps.month = 2
        comps.day = 12
        comps.hour = 0
        comps.minute = 0
        comps.second = 0
        if let target = calendar.date(from: comps) {
            let diff = Int(target.timeIntervalSince(Date()))
            if diff > 0 {
                let days = diff / 86400
                let hours = (diff % 86400) / 3600
                let minutes = (diff % 3600) / 60
                let seconds = diff % 60
                if days > 0 {
                    return String(format: "%d %@ %02d:%02d:%02d", days, dayLabel, hours, minutes, seconds)
                } else {
                    return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
                }
            }
        }
        return "00:00:00"
    }
    
    // Backward compatibility wrapper
    static func getOB57CountdownString(dayLabel: String = "Hari") -> String {
        return getOB56CountdownString(dayLabel: dayLabel)
    }
    
    func getLiveCountdownString(dayLabel: String = "Hari") -> String {
        if !expiryDateString.isEmpty && !expiryDateString.contains("OB55") && !expiryDateString.contains("OB56") && !expiryDateString.contains("OB57") && !expiryDateString.contains("Hari") && !expiryDateString.contains("Days") {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            if let targetDate = formatter.date(from: expiryDateString) {
                let diff = Int(targetDate.timeIntervalSince(Date()))
                if diff > 0 {
                    let days = diff / 86400
                    let hours = (diff % 86400) / 3600
                    let minutes = (diff % 3600) / 60
                    let seconds = diff % 60
                    if days > 0 {
                        return String(format: "%d %@ %02d:%02d:%02d", days, dayLabel, hours, minutes, seconds)
                    } else {
                        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
                    }
                } else {
                    return "Kedaluwarsa"
                }
            }
        }
        return AuthService.getOB56CountdownString(dayLabel: dayLabel)
    }
    
    static let ob56TargetDate: Date = {
        var comps = DateComponents()
        comps.year = 2027
        comps.month = 2
        comps.day = 12
        comps.hour = 0
        comps.minute = 0
        comps.second = 0
        return Calendar.current.date(from: comps) ?? Date(timeIntervalSince1970: 1802390400)
    }()
    
    // Compatibility alias
    static var ob57TargetDate: Date { ob56TargetDate }
    
    static func isOB56Reached() -> Bool {
        return false
    }
    
    // Compatibility alias
    static func isOB57Reached() -> Bool {
        return isOB56Reached()
    }
    
    private var sessionMonitorTimer: Timer?
    
    init() {
        // Proteksi Anti-Debugging & Anti-Tamper
        SecurityShield.shared.enableAntiDebugging()
        if SecurityShield.shared.isTamperDetected() {
            exit(0)
        }
        
        // Bersihkan total seluruh HTTP cache di URLCache shared
        URLCache.shared.removeAllCachedResponses()
        
        // Deteksi Instalasi Baru / Update Build:
        // Pertahankan HWID & Device User ID di Keychain agar lisensi yang sudah dikunci ke iPhone ini tidak tertolak setelah update IPA!
        // Reset seluruh toggle fitur ke OFF agar hanya menyala saat diaktifkan manual oleh user.
        let currentBuild = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "238"
        let activeBuild = UserDefaults.standard.string(forKey: "goddatax_active_build")
        if activeBuild != currentBuild {
            URLCache.shared.removeAllCachedResponses()
            let featureKeys = [
                "feat_screen_anti_sleep",
                "feat_screen_smooth_drag",
                "feat_touch_sampling_boost",
                "feat_cpu_qos",
                "feat_memory_purge",
                "feat_network_qos",
                "feat_dns_optimize",
                "feat_audio_latency",
                "feat_bg_suspend",
                "feat_thermal_guard",
                "gdx_master_touch_enabled"
            ]
            for fKey in featureKeys {
                UserDefaults.standard.set(false, forKey: fKey)
            }
            UserDefaults.standard.set(currentBuild, forKey: "goddatax_active_build")
        }
        
        self.hwid = getOrGenerateHWID()
        self.deviceUserId = getOrGenerateDeviceUserId()
        self.expiryDateString = AuthService.getOB56CountdownString()
        checkStoredSession()
        startSessionMonitoring()
        syncUserWithFirebase()
    }
    
    private func startSessionMonitoring() {
        NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.checkOB56Status()
            self?.syncUserWithFirebase()
        }
        
        sessionMonitorTimer?.invalidate()
        sessionMonitorTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            self?.checkOB57UpdateRealtime()
            if self?.isAuthenticated == true {
                self?.syncUserWithFirebase()
            }
        }
        checkOB57UpdateRealtime()
    }
    
    func checkOB56Status() {
        checkOB57UpdateRealtime()
    }
    
    /// Real-time OB57 detection via Apple App Store Lookup: if Free Fire updates beyond OB56 (1.135.x -> 1.136+ / OB57),
    /// immediately eject the logged-in user and block all OB56 licenses.
    func checkOB57UpdateRealtime(completion: ((Bool, String?) -> Void)? = nil) {
        guard let url = URL(string: AppConfig.ffLookupURL) else {
            completion?(self.isOB57Expired, nil)
            return
        }
        var req = createNoCacheRequest(url: url)
        req.httpMethod = "GET"
        req.timeoutInterval = 5.0
        
        URLSession.shared.dataTask(with: req) { [weak self] data, _, err in
            guard let self = self, let data = data, err == nil,
                  let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
                  let results = json["results"] as? [[String: Any]],
                  let first = results.first,
                  let storeVer = first["version"] as? String else {
                completion?(self?.isOB57Expired ?? false, nil)
                return
            }
            
            let notes = (first["releaseNotes"] as? String ?? "").uppercased()
            let parts = storeVer.split(separator: ".").compactMap { Int($0) }
            let major = parts.count > 0 ? parts[0] : 1
            let minor = parts.count > 1 ? parts[1] : 135
            let isOB57 = notes.contains("OB57") || major > 1 || (major == 1 && minor > 135)
            
            if isOB57 {
                let msg = "Free Fire telah update ke OB57 (v\(storeVer)). Lisensi OB56 otomatis dinonaktifkan!"
                DispatchQueue.main.async {
                    self.isOB57Expired = true
                    self.logout()
                    self.errorMessage = msg
                    completion?(true, msg)
                }
            } else {
                completion?(false, nil)
            }
        }.resume()
    }
    
    // Compatibility alias
    func checkOB57Status() {
        checkOB56Status()
    }
    
    func getOrGenerateHWID() -> String {
        // 1. Check iOS Keychain (persists across app uninstall and reinstall on this device!)
        if let keychainHWID = KeychainHelper.load(key: hwidStorage), !keychainHWID.isEmpty {
            UserDefaults.standard.set(keychainHWID, forKey: hwidStorage)
            return keychainHWID
        }
        
        // 2. Check UserDefaults
        if let stored = UserDefaults.standard.string(forKey: hwidStorage), !stored.isEmpty {
            KeychainHelper.save(key: hwidStorage, value: stored)
            return stored
        }
        
        // 3. Generate stable hardware ID based on vendor ID or persistent UUID
        let vendorId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
        let prefix = "GDX-IOS"
        let shortId = String(vendorId.prefix(12)).uppercased()
        let newHWID = "\(prefix)-\(shortId)"
        
        // Persist to Keychain and UserDefaults
        KeychainHelper.save(key: hwidStorage, value: newHWID)
        UserDefaults.standard.set(newHWID, forKey: hwidStorage)
        return newHWID
    }
    
    func getOrGenerateDeviceUserId() -> String {
        // 1. Check iOS Keychain (persists across uninstall/reinstall!)
        if let keychainUser = KeychainHelper.load(key: deviceUserStorage), !keychainUser.isEmpty {
            UserDefaults.standard.set(keychainUser, forKey: deviceUserStorage)
            return keychainUser
        }
        
        // 2. Check UserDefaults
        if let stored = UserDefaults.standard.string(forKey: deviceUserStorage), !stored.isEmpty {
            KeychainHelper.save(key: deviceUserStorage, value: stored)
            return stored
        }
        
        // 3. Generate deterministic user ID derived directly from the persistent HWID
        // This ensures that even across fresh reinstalls, the exact same User ID is produced!
        let clean = self.hwid.replacingOccurrences(of: "-", with: "").replacingOccurrences(of: "GDXIOS", with: "").lowercased()
        let suffix = clean.count >= 8 ? String(clean.prefix(8)) : "00b9987d"
        let generated = "user-\(suffix)"
        
        // Persist to Keychain and UserDefaults
        KeychainHelper.save(key: deviceUserStorage, value: generated)
        UserDefaults.standard.set(generated, forKey: deviceUserStorage)
        return generated
    }
    
    /// Syncs user with Firebase, locks 1 Device 1 User, and logs out user if OB55 expired or upgraded to OB56
    func syncUserWithFirebase() {
        let cleanBaseURL = firebaseDatabaseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard !cleanBaseURL.isEmpty else { return }
        
        // 1. Check Global App Config (OB55 & OB56 active)
        if let configURL = URL(string: "\(cleanBaseURL)/app_config.json") {
            var req = createNoCacheRequest(url: configURL)
            req.httpMethod = "GET"
            req.timeoutInterval = 3.0
            URLSession.shared.dataTask(with: req) { [weak self] data, res, err in
                guard let self = self, let data = data, err == nil,
                      let httpRes = res as? HTTPURLResponse, httpRes.statusCode == 200,
                      let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return }
                
                // Server maintenance check
                if let status = json["status"] as? String, status.lowercased() == "maintenance" {
                    DispatchQueue.main.async {
                        self.logout()
                        self.errorMessage = "Server sedang dalam pemeliharaan (maintenance)."
                    }
                    return
                }
                
                // Active version check: OB55 & OB56 are fully valid and active!
                // Only prompt if server explicitly requires OB57+
                if let activeVer = json["active_version"] as? String {
                    let upper = activeVer.uppercased().trimmingCharacters(in: .whitespaces)
                    if upper != "OB55" && upper != "OB56" && upper.starts(with: "OB") {
                        if let verNum = Int(upper.replacingOccurrences(of: "OB", with: "")), verNum > 56 {
                            DispatchQueue.main.async {
                                self.logout()
                                self.errorMessage = "Aplikasi versi OB56 telah kedaluwarsa. Silakan perbarui ke \(activeVer)!"
                            }
                            return
                        }
                    }
                }
            }.resume()
        }
        
        // 2. Query /users/{deviceUserId}.json to enforce 1 Device 1 User lock and fetch expiry
        guard let userURL = URL(string: "\(cleanBaseURL)/users/\(self.deviceUserId).json") else { return }
        var userReq = createNoCacheRequest(url: userURL)
        userReq.httpMethod = "GET"
        userReq.timeoutInterval = 4.0
        
        URLSession.shared.dataTask(with: userReq) { [weak self] data, res, err in
            guard let self = self, let data = data, err == nil,
                  let httpRes = res as? HTTPURLResponse, httpRes.statusCode == 200 else { return }
            
            let rawStr = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if rawStr == "null" || rawStr.isEmpty {
                // User does not exist yet: auto-register to Firebase immediately
                self.recordUserInFirebase(key: self.currentKey)
                return
            }
            
            guard let userDict = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return }
            
            // Check status (banned / expired)
            if let status = userDict["status"] as? String {
                if status.lowercased() == "expired" {
                    DispatchQueue.main.async {
                        self.logout()
                        self.errorMessage = "Masa aktif lisensi Anda telah berakhir."
                    }
                    return
                } else if status.lowercased() == "banned" {
                    DispatchQueue.main.async {
                        self.logout()
                        self.errorMessage = "Akun/Device Anda telah dinonaktifkan."
                    }
                    return
                }
            }
            
            // Check 1 Device 1 User lock: verify locked_hwid matches this iPhone's HWID
            if let lockedHwid = userDict["locked_hwid"] as? String, !lockedHwid.isEmpty, lockedHwid != "GDX-IOS-DEFAULT" {
                if lockedHwid != self.hwid {
                    DispatchQueue.main.async {
                        self.logout()
                        self.errorMessage = "User ID ini terkunci pada perangkat lain (1 Device 1 User)!"
                    }
                    return
                }
            }
            
            // Update expiry display: show countdown to OB56
            if let exp = userDict["expiry"] as? String, !exp.isEmpty {
                DispatchQueue.main.async {
                    if exp.uppercased() == "OB55" || exp.uppercased().contains("OB55") || exp.uppercased() == "OB56" {
                        self.expiryDateString = AuthService.getOB56CountdownString()
                    } else {
                        self.expiryDateString = exp
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.expiryDateString = AuthService.getOB56CountdownString()
                }
            }
            
            // 3. Query /licenses/{currentKey}.json to verify strict 1 License = 1 Device lock in real-time
            if !self.currentKey.isEmpty,
               let encodedLic = self.currentKey.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
               let licenseURL = URL(string: "\(cleanBaseURL)/licenses/\(encodedLic).json") {
                var licReq = self.createNoCacheRequest(url: licenseURL)
                licReq.httpMethod = "GET"
                licReq.timeoutInterval = 4.0
                URLSession.shared.dataTask(with: licReq) { [weak self] data, res, err in
                    guard let self = self, let data = data, err == nil,
                          let httpRes = res as? HTTPURLResponse, httpRes.statusCode == 200 else { return }
                    let rawLic = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                    if rawLic == "null" || rawLic.isEmpty {
                        DispatchQueue.main.async {
                            self.logout()
                            self.errorMessage = "Lisensi telah dihapus atau tidak berlaku."
                        }
                        return
                    }
                    guard let licDict = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return }
                    
                    if let lockedHwid = licDict["locked_hwid"] as? String, !lockedHwid.isEmpty {
                        if lockedHwid != self.hwid {
                            DispatchQueue.main.async {
                                self.logout()
                                self.errorMessage = "Lisensi Anda telah dipakai pada perangkat lain (1 License = 1 Perangkat)!"
                            }
                            return
                        }
                    }
                    if let active = licDict["active"] as? Bool, !active {
                        DispatchQueue.main.async {
                            self.logout()
                            self.errorMessage = "Lisensi telah dinonaktifkan."
                        }
                        return
                    }
                    if let status = licDict["status"] as? String, (status.lowercased() == "expired" || status.lowercased() == "banned") {
                        DispatchQueue.main.async {
                            self.logout()
                            self.errorMessage = "Lisensi telah dinonaktifkan atau kedaluwarsa."
                        }
                    }
                }.resume()
            }
            
            // Keep device active record up to date in Firebase
            self.recordUserInFirebase(key: self.currentKey)
        }.resume()
    }
    
    private func checkStoredSession() {
        if let savedKey = UserDefaults.standard.string(forKey: authKeyStorage), !savedKey.isEmpty {
            self.currentKey = savedKey
            self.isAuthenticated = true
        }
    }
    
    func login(key: String, completion: @escaping (Bool, String) -> Void) {
        let rawTrimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        let upperKey = rawTrimmed.uppercased()
        guard !rawTrimmed.isEmpty else {
            self.errorMessage = "Silakan masukkan lisensi"
            completion(false, "Silakan masukkan lisensi")
            return
        }
        
        if isOB57Expired {
            let msg = "Free Fire telah update ke OB57. Lisensi OB56 sudah tidak berlaku!"
            self.errorMessage = msg
            completion(false, msg)
            return
        }
        
        isVerifying = true
        errorMessage = nil
        
        // Check real-time OB57 App Store update first before accepting any license
        checkOB57UpdateRealtime { [weak self] isOB57, ob57Msg in
            guard let self = self else { return }
            if isOB57 {
                let msg = ob57Msg ?? "Free Fire telah update ke OB57. Lisensi OB56 sudah tidak berlaku!"
                DispatchQueue.main.async {
                    self.isVerifying = false
                    self.errorMessage = msg
                    completion(false, msg)
                }
                return
            }
            
            // 1. Attempt Realtime Database verification via Firebase REST API (strict 1 License = 1 Device)
            self.verifyWithFirebase(key: rawTrimmed) { [weak self] isFirebaseValid, matchedKey, firebaseMsg in
                guard let self = self else { return }
                
                DispatchQueue.main.async {
                    if isFirebaseValid {
                        self.acceptLogin(key: matchedKey, completion: completion)
                    } else if firebaseMsg.contains("1 License = 1 Device") || firebaseMsg.contains("1 License = 1 Perangkat") || firebaseMsg.contains("sudah digunakan") || firebaseMsg.contains("terkunci") || firebaseMsg.contains("kedaluwarsa") || firebaseMsg.contains("tidak aktif") {
                        self.isVerifying = false
                        self.errorMessage = firebaseMsg
                        completion(false, firebaseMsg)
                    } else if self.validKeyHashes.contains(SecurityShield.sha256(upperKey)) || upperKey.hasPrefix("GDX-IOS-") {
                        self.checkPreApprovedKeyLock(key: upperKey) { isLockedToOther in
                            DispatchQueue.main.async {
                                if isLockedToOther {
                                    self.isVerifying = false
                                    let msg = "License sudah digunakan di iPhone lain (1 License = 1 Device)!"
                                    self.errorMessage = msg
                                    completion(false, msg)
                                } else {
                                    self.lockLicenseToThisDevice(key: upperKey)
                                    self.acceptLogin(key: upperKey, completion: completion)
                                }
                            }
                        }
                    } else {
                        self.isVerifying = false
                        let errMsg = "License salah!"
                        self.errorMessage = errMsg
                        completion(false, errMsg)
                    }
                }
            }
        }
    }
    
    private func checkPreApprovedKeyLock(key: String, completion: @escaping (Bool) -> Void) {
        let cleanBaseURL = firebaseDatabaseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard let url = URL(string: "\(cleanBaseURL)/licenses/\(key).json") else {
            completion(false)
            return
        }
        var req = createNoCacheRequest(url: url)
        req.httpMethod = "GET"
        req.timeoutInterval = 4.0
        URLSession.shared.dataTask(with: req) { [weak self] data, res, err in
            guard let self = self, let data = data, err == nil,
                  let dict = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
                  let lockedHwid = dict["locked_hwid"] as? String, !lockedHwid.isEmpty else {
                completion(false)
                return
            }
            if lockedHwid != self.hwid {
                completion(true) // Locked to another device!
            } else {
                completion(false) // Locked to this device, permitted
            }
        }.resume()
    }
    
    func lockLicenseToThisDevice(key: String, existingDict: [String: Any]? = nil) {
        let cleanBaseURL = firebaseDatabaseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard !cleanBaseURL.isEmpty, let url = URL(string: "\(cleanBaseURL)/licenses/\(key).json") else { return }
        
        let formatter = ISO8601DateFormatter()
        let now = formatter.string(from: Date())
        
        let existingExpiry = existingDict?["expiry"] as? String ?? AuthService.getOB56CountdownString()
        let existingExpiryDate = existingDict?["expiry_date"] as? String ?? "2027-02-12"
        let existingStatus = existingDict?["status"] as? String ?? "active"
        
        // Auto-generate all required child fields in Firebase Realtime Database
        let payload: [String: Any] = [
            "active": true,
            "status": existingStatus,
            "expiry": existingExpiry,
            "expiry_date": existingExpiryDate,
            "duration": "Sampai Update FF Berikutnya",
            "activated_at": now,
            "device_model": UIDevice.current.model,
            "locked_hwid": self.hwid,
            "locked_device_user": self.deviceUserId,
            "version": AppConfig.targetOBVersion,
            "platform": "iOS"
        ]
        
        guard let httpBody = try? JSONSerialization.data(withJSONObject: payload, options: []) else { return }
        var req = createNoCacheRequest(url: url)
        // Gunakan PUT agar menggantikan nilai simpel (seperti true / "active") menjadi objek beranak lengkap
        req.httpMethod = "PUT"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = httpBody
        req.timeoutInterval = 4.0
        URLSession.shared.dataTask(with: req) { _, _, _ in }.resume()
    }
    
    private func acceptLogin(key: String, completion: @escaping (Bool, String) -> Void) {
        self.isVerifying = false
        self.currentKey = key
        self.isAuthenticated = true
        UserDefaults.standard.set(key, forKey: self.authKeyStorage)
        
        // Register / record user session in Firebase Database asynchronously
        self.recordUserInFirebase(key: key)
        self.syncUserWithFirebase()
        
        completion(true, "Akses Lisensi Diterima")
    }
    
    private func createNoCacheRequest(url: URL) -> URLRequest {
        var req = URLRequest(url: url)
        req.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        req.setValue("no-cache, no-store, must-revalidate", forHTTPHeaderField: "Cache-Control")
        req.setValue("no-cache", forHTTPHeaderField: "Pragma")
        return req
    }
    
    /// Queries Firebase Realtime Database REST API (case-insensitive key match + 1 License 1 Device lock)
    private func verifyWithFirebase(key: String, completion: @escaping (Bool, String, String) -> Void) {
        let cleanBaseURL = firebaseDatabaseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let encodedKey = key.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? key
        guard let directURL = URL(string: "\(cleanBaseURL)/licenses/\(encodedKey).json") else {
            completion(false, key, "Invalid URL")
            return
        }
        
        var request = createNoCacheRequest(url: directURL)
        request.httpMethod = "GET"
        request.timeoutInterval = 5.0
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            if let data = data, error == nil,
               let httpRes = response as? HTTPURLResponse, httpRes.statusCode == 200,
               let jsonString = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
               jsonString != "null", !jsonString.isEmpty {
                let parsed = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
                self.evaluateLicenseValue(parsed, rawString: jsonString, actualKey: key, completion: completion)
                return
            }
            
            // Fallback: Fetch /licenses.json and match key case-insensitively (e.g. "gdx" vs "GDX", "sai" vs "SAI")
            guard let allURL = URL(string: "\(cleanBaseURL)/licenses.json") else {
                completion(false, key, "License salah!")
                return
            }
            var allReq = self.createNoCacheRequest(url: allURL)
            allReq.httpMethod = "GET"
            allReq.timeoutInterval = 5.0
            
            URLSession.shared.dataTask(with: allReq) { [weak self] allData, allRes, allErr in
                guard let self = self else { return }
                guard let allData = allData, allErr == nil,
                      let httpRes = allRes as? HTTPURLResponse, httpRes.statusCode == 200,
                      let allDict = (try? JSONSerialization.jsonObject(with: allData)) as? [String: Any] else {
                    completion(false, key, "License salah!")
                    return
                }
                
                let targetLower = key.lowercased()
                if let matchedPair = allDict.first(where: { $0.key.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == targetLower }) {
                    let actualFirebaseKey = matchedPair.key
                    let rawFragment: String
                    if let subData = try? JSONSerialization.data(withJSONObject: matchedPair.value, options: [.fragmentsAllowed]),
                       let str = String(data: subData, encoding: .utf8) {
                        rawFragment = str
                    } else {
                        rawFragment = "\(matchedPair.value)"
                    }
                    self.evaluateLicenseValue(matchedPair.value, rawString: rawFragment, actualKey: actualFirebaseKey, completion: completion)
                } else {
                    completion(false, key, "License salah!")
                }
            }.resume()
        }.resume()
    }
    
    private func evaluateLicenseValue(_ value: Any?, rawString: String, actualKey: String, completion: @escaping (Bool, String, String) -> Void) {
        if let dict = value as? [String: Any] {
            if let status = dict["status"] as? String, (status.lowercased() == "expired" || status.lowercased() == "banned") {
                completion(false, actualKey, "Lisensi telah kedaluwarsa atau dinonaktifkan")
                return
            }
            if let active = dict["active"] as? Bool, !active {
                completion(false, actualKey, "Lisensi tidak aktif")
                return
            }
            
            if let lockedHwid = dict["locked_hwid"] as? String, !lockedHwid.isEmpty {
                if lockedHwid != self.hwid {
                    completion(false, actualKey, "License sudah digunakan di iPhone lain (1 License = 1 Device)!")
                    return
                }
            } else if let boundDevice = dict["device_id"] as? String, !boundDevice.isEmpty {
                if boundDevice != self.hwid && boundDevice != self.deviceUserId {
                    completion(false, actualKey, "License sudah digunakan di iPhone lain (1 License = 1 Device)!")
                    return
                }
            } else {
                self.lockLicenseToThisDevice(key: actualKey, existingDict: dict)
            }
            
            completion(true, actualKey, "Akses Lisensi Diterima")
        } else if let boolVal = value as? Bool {
            if boolVal {
                self.lockLicenseToThisDevice(key: actualKey)
                completion(true, actualKey, "Akses Lisensi Diterima")
            } else {
                completion(false, actualKey, "Lisensi tidak aktif")
            }
        } else {
            let lower = rawString.lowercased()
            if lower == "false" || lower.contains("\"active\":false") || lower.contains("\"status\":\"expired\"") || lower.contains("banned") || lower.contains("inactive") {
                completion(false, actualKey, "Lisensi telah kedaluwarsa")
            } else {
                self.lockLicenseToThisDevice(key: actualKey)
                completion(true, actualKey, "Akses Lisensi Diterima")
            }
        }
    }
    
    /// Records iOS user login & HWID into Firebase Realtime Database: /users/{deviceUserId}.json
    func recordUserInFirebase(key: String = "") {
        let cleanBaseURL = firebaseDatabaseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard !cleanBaseURL.isEmpty, let userUrl = URL(string: "\(cleanBaseURL)/users/\(self.deviceUserId).json") else { return }
        
        let formatter = ISO8601DateFormatter()
        let now = formatter.string(from: Date())
        
        let payload: [String: Any] = [
            "hwid": self.hwid,
            "locked_hwid": self.hwid,
            "device_user_id": self.deviceUserId,
            "license_key": key.isEmpty ? (self.currentKey.isEmpty ? "OB56VIP" : self.currentKey) : key,
            "expiry": self.expiryDateString,
            "status": "active",
            "last_login": now,
            "platform": "iOS",
            "version": AppConfig.targetOBVersion,
            "device_model": UIDevice.current.model,
            "system_version": UIDevice.current.systemVersion
        ]
        
        guard let httpBody = try? JSONSerialization.data(withJSONObject: payload, options: []) else { return }
        
        var userReq = URLRequest(url: userUrl)
        userReq.httpMethod = "PATCH"
        userReq.setValue("application/json", forHTTPHeaderField: "Content-Type")
        userReq.httpBody = httpBody
        userReq.timeoutInterval = 5.0
        URLSession.shared.dataTask(with: userReq) { _, _, _ in }.resume()
        
        if let hwidUrl = URL(string: "\(cleanBaseURL)/users/\(self.hwid).json") {
            var hwidReq = URLRequest(url: hwidUrl)
            hwidReq.httpMethod = "PATCH"
            hwidReq.setValue("application/json", forHTTPHeaderField: "Content-Type")
            hwidReq.httpBody = httpBody
            hwidReq.timeoutInterval = 5.0
            URLSession.shared.dataTask(with: hwidReq) { _, _, _ in }.resume()
        }
    }
    
    func logout() {
        UserDefaults.standard.removeObject(forKey: authKeyStorage)
        self.currentKey = ""
        self.isAuthenticated = false
    }
}

// MARK: - iOS Keychain Persistent Storage (Survives App Delete & Reinstall)
struct KeychainHelper {
    static let service = "com.goddatax.ios.device"
    
    static func save(key: String, value: String) {
        guard let data = value.data(using: .utf8) else { return }
        
        // Remove existing item if any
        let deleteQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(deleteQuery as CFDictionary)
        
        // Add item with AccessibleAfterFirstUnlockThisDeviceOnly to ensure it stays on this physical device
        let addQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        SecItemAdd(addQuery as CFDictionary, nil)
    }
    
    static func load(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        
        if status == errSecSuccess, let data = dataTypeRef as? Data {
            return String(data: data, encoding: .utf8)
        }
        return nil
    }
    
    static func delete(key: String) {
        let deleteQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(deleteQuery as CFDictionary)
    }
    
    static func clearAll() {
        let secClasses = [
            kSecClassGenericPassword,
            kSecClassInternetPassword,
            kSecClassCertificate,
            kSecClassKey,
            kSecClassIdentity
        ]
        for secClass in secClasses {
            let query: [String: Any] = [
                kSecClass as String: secClass,
                kSecAttrService as String: service
            ]
            SecItemDelete(query as CFDictionary)
        }
    }
}
