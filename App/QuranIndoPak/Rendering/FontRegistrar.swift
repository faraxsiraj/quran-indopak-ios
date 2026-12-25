import Foundation
import CoreText
import UIKit

enum FontRegistrationStatus: Equatable {
    case registered(postScriptName: String)
    case missingLicensedFont
    case registrationFailed(String)
}

enum FontRegistrar {
    /// Looks for a developer-supplied IndoPak Nastaleeq TTF. The font is not committed
    /// because its Sadaqa-e-Jaria terms require permission before redistribution.
    static func registerLicensedFonts() -> FontRegistrationStatus {
        let candidates = [
            Bundle.main.url(forResource: "IndopakNastaleeq", withExtension: "ttf"),
            Bundle.main.url(forResource: "indopak-nastaleeq", withExtension: "ttf"),
            Bundle.main.resourceURL?.appendingPathComponent("Fonts/IndopakNastaleeq.ttf"),
        ].compactMap { $0 }

        guard let url = candidates.first(where: { FileManager.default.fileExists(atPath: $0.path) }) else {
            return .missingLicensedFont
        }

        var error: Unmanaged<CFError>?
        let ok = CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
        if !ok {
            let message = error?.takeRetainedValue().localizedDescription ?? "unknown CoreText registration error"
            return .registrationFailed(message)
        }

        if let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
           let first = descriptors.first,
           let name = CTFontDescriptorCopyAttribute(first, kCTFontNameAttribute) as? String {
            return .registered(postScriptName: name)
        }
        return .registered(postScriptName: "IndopakNastaleeq")
    }

    static func uiFont(size: CGFloat, status: FontRegistrationStatus) -> UIFont {
        if case .registered(let name) = status, let font = UIFont(name: name, size: size) {
            return font
        }
        // Fallback keeps the scaffold usable for layout inspection. IndoPak waqf marks
        // and Nastaleeq joining will not be authentic until the licensed font is installed.
        return UIFont(name: "GeezaPro", size: size) ?? UIFont.systemFont(ofSize: size)
    }
}
