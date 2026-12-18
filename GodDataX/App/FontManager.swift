import SwiftUI
import CoreText

public enum AppFont {
    public static func registerFonts() {
        let fonts = [
            "goddatax_regular",
            "goddatax_medium",
            "goddatax_semibold",
            "goddatax_bold",
            "goddatax_extrabold",
            "goddatax_condensed",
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
    public static func goddatax(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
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
        return goddatax(size, weight: weight)
    }
}
