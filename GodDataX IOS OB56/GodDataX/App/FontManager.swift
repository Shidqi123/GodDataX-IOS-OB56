import SwiftUI
import CoreText

public enum AppFont {
    public static func registerFonts() {
        let fonts = [
            "axgc_regular",
            "axgc_medium",
            "axgc_semibold",
            "axgc_bold",
            "axgc_extrabold",
            "condensed",
            "Rajdhani-Bold",
            "Rajdhani-SemiBold",
            "Rajdhani-Medium",
            "Rajdhani-Regular"
        ]
        
        for fontName in fonts {
            var foundUrl: URL? = Bundle.main.url(forResource: fontName, withExtension: "ttf")
            if foundUrl == nil {
                foundUrl = Bundle.main.url(forResource: fontName, withExtension: "ttf", subdirectory: "Fonts")
            }
            
            if let url = foundUrl {
                var error: Unmanaged<CFError>?
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
            }
        }
    }
}

extension Font {
    public static func axgc(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let fontName: String
        switch weight {
        case .heavy, .black:
            fontName = "AXGC-ExtraBold"
        case .bold:
            fontName = "AXGC-Bold"
        case .semibold:
            fontName = "AXGC-SemiBold"
        case .medium:
            fontName = "AXGC-Medium"
        default:
            fontName = "AXGC-Regular"
        }
        
        if UIFont(name: fontName, size: size) != nil {
            return Font.custom(fontName, size: size)
        }
        return Font.system(size: size, weight: weight, design: .rounded)
    }
    
    public static func condensed(_ size: CGFloat) -> Font {
        if UIFont(name: "RobotoCondensed-Regular", size: size) != nil {
            return Font.custom("RobotoCondensed-Regular", size: size)
        }
        return Font.system(size: size, weight: .regular, design: .default)
    }
    
    public static func rajdhani(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        return axgc(size, weight: weight)
    }
}
