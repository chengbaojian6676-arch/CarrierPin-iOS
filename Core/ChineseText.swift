import Foundation

enum ChineseText {
    private static let bundle: Bundle = {
        guard let path = Bundle.main.path(forResource: "zh-Hans", ofType: "lproj"),
              let localized = Bundle(path: path) else { return .main }
        return localized
    }()

    static func value(_ source: String) -> String {
        bundle.localizedString(forKey: source, value: source, table: "Localizable")
    }
}

