import SwiftUI
import Combine

class FreeFireIconManager: ObservableObject {
    static let shared = FreeFireIconManager()
    
    @Published var ffImage: UIImage?
    @Published var ffMaxImage: UIImage?
    @Published var ffIconURL: URL?
    @Published var ffMaxIconURL: URL?
    @Published var ffVersion: String = UserDefaults.standard.string(forKey: "cached_ff_app_version") ?? ""
    @Published var ffMaxVersion: String = UserDefaults.standard.string(forKey: "cached_ffmax_app_version") ?? ""
    @Published var ffReleaseCode: String = UserDefaults.standard.string(forKey: "cached_ff_release_code") ?? ""
    @Published var ffMaxReleaseCode: String = UserDefaults.standard.string(forKey: "cached_ffmax_release_code") ?? ""
    @Published var isLoading: Bool = false
    
    private let ffCacheKey = "cached_ff_icon_url_v2"
    private let ffMaxCacheKey = "cached_ff_max_icon_url_v2"
    
    init() {
        if let ffBundled = UIImage(named: "FFLogo") {
            self.ffImage = ffBundled
        }
        if let ffMaxBundled = UIImage(named: "FFMaxLogo") {
            self.ffMaxImage = ffMaxBundled
        }
        
        if let ffSaved = UserDefaults.standard.string(forKey: ffCacheKey), let url = URL(string: ffSaved) {
            self.ffIconURL = url
            downloadImage(from: url) { [weak self] img in
                if let img = img {
                    DispatchQueue.main.async { self?.ffImage = img }
                }
            }
        }
        if let ffMaxSaved = UserDefaults.standard.string(forKey: ffMaxCacheKey), let url = URL(string: ffMaxSaved) {
            self.ffMaxIconURL = url
            downloadImage(from: url) { [weak self] img in
                if let img = img {
                    DispatchQueue.main.async { self?.ffMaxImage = img }
                }
            }
        }
        
        fetchLatestIcons()
    }
    
    func getImage(for bundleId: String) -> UIImage {
        if bundleId.contains("max") {
            return ffMaxImage ?? UIImage(named: "FFMaxLogo") ?? UIImage()
        } else {
            return ffImage ?? UIImage(named: "FFLogo") ?? UIImage()
        }
    }
    
    func getVersion(for bundleId: String) -> String {
        if bundleId.contains("max") {
            return ffMaxVersion
        } else {
            return ffVersion
        }
    }
    
    func getReleaseCode(for bundleId: String) -> String {
        if bundleId.contains("max") {
            return ffMaxReleaseCode
        } else {
            return ffReleaseCode
        }
    }
    
    func fetchLatestIcons() {
        isLoading = true
        
        fetchAppStoreMetadata(urlString: AppConfig.ffLookupURL) { [weak self] artworkURL, version, releaseCode in
            guard let self = self else { return }
            DispatchQueue.main.async {
                if let version = version, !version.isEmpty {
                    self.ffVersion = version
                    UserDefaults.standard.set(version, forKey: "cached_ff_app_version")
                }
                if let releaseCode = releaseCode, !releaseCode.isEmpty {
                    self.ffReleaseCode = releaseCode
                    UserDefaults.standard.set(releaseCode, forKey: "cached_ff_release_code")
                }
                if let artworkURL = artworkURL {
                    self.ffIconURL = artworkURL
                    UserDefaults.standard.set(artworkURL.absoluteString, forKey: self.ffCacheKey)
                    self.downloadImage(from: artworkURL) { img in
                        guard let img = img else { return }
                        DispatchQueue.main.async { self.ffImage = img }
                    }
                }
            }
        }
        
        fetchAppStoreMetadata(urlString: AppConfig.ffMaxLookupURL) { [weak self] artworkURL, version, releaseCode in
            guard let self = self else { return }
            DispatchQueue.main.async {
                if let version = version, !version.isEmpty {
                    self.ffMaxVersion = version
                    UserDefaults.standard.set(version, forKey: "cached_ffmax_app_version")
                }
                if let releaseCode = releaseCode, !releaseCode.isEmpty {
                    self.ffMaxReleaseCode = releaseCode
                    UserDefaults.standard.set(releaseCode, forKey: "cached_ffmax_release_code")
                }
                if let artworkURL = artworkURL {
                    self.ffMaxIconURL = artworkURL
                    UserDefaults.standard.set(artworkURL.absoluteString, forKey: self.ffMaxCacheKey)
                    self.downloadImage(from: artworkURL) { img in
                        guard let img = img else { return }
                        DispatchQueue.main.async { self.ffMaxImage = img }
                    }
                }
            }
        }
    }
    
    private func fetchAppStoreMetadata(urlString: String, completion: @escaping (URL?, String?, String?) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(nil, nil, nil)
            return
        }
        
        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.timeoutInterval = 10
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            guard let data = data, error == nil else {
                completion(nil, nil, nil)
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let results = json["results"] as? [[String: Any]],
                   let firstItem = results.first {
                    
                    let ver = firstItem["version"] as? String
                    var relCode: String? = nil
                    if let relDate = firstItem["currentVersionReleaseDate"] as? String {
                        let digits = relDate.prefix(10).replacingOccurrences(of: "-", with: "")
                        if digits.count == 8 { relCode = digits }
                    }
                    
                    var artURL: URL? = nil
                    if let artwork512 = firstItem["artworkUrl512"] as? String {
                        artURL = URL(string: artwork512)
                    } else if let artwork100 = firstItem["artworkUrl100"] as? String {
                        artURL = URL(string: artwork100)
                    }
                    
                    completion(artURL, ver, relCode)
                    return
                }
            } catch {
                print("JSON parsing error: \(error.localizedDescription)")
            }
            completion(nil, nil, nil)
        }.resume()
    }
    
    private func downloadImage(from url: URL, completion: @escaping (UIImage?) -> Void) {
        URLSession.shared.dataTask(with: url) { data, _, _ in
            if let data = data, let image = UIImage(data: data) {
                completion(image)
            } else {
                completion(nil)
            }
        }.resume()
    }
}
