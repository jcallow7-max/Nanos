import UIKit

// Each color saves by name so it comes back after relaunching the app.
enum NanosTheme: String, CaseIterable, Codable {
    case graphite = "Graphite"
    case silver = "Silver"
    case blue = "Blue"
    case purple = "Purple"
    case pink = "Pink"

    static var saved: NanosTheme {
        let savedName = UserDefaults.standard.string(forKey: "nanos.theme")
        return NanosTheme(rawValue: savedName ?? "") ?? .graphite
    }

    func save() {
        UserDefaults.standard.set(rawValue, forKey: "nanos.theme")
    }

    var bodyColor: UIColor {
        switch self {
        case .graphite: return UIColor(red: 0.19, green: 0.20, blue: 0.22, alpha: 1)
        case .silver: return UIColor(red: 0.70, green: 0.72, blue: 0.74, alpha: 1)
        case .blue: return UIColor(red: 0.12, green: 0.48, blue: 0.82, alpha: 1)
        case .purple: return UIColor(red: 0.48, green: 0.28, blue: 0.72, alpha: 1)
        case .pink: return UIColor(red: 0.86, green: 0.30, blue: 0.52, alpha: 1)
        }
    }

    var highlightColor: UIColor {
        switch self {
        case .graphite, .silver: return UIColor(red: 0.10, green: 0.43, blue: 0.82, alpha: 1)
        case .blue: return UIColor(red: 0.05, green: 0.35, blue: 0.72, alpha: 1)
        case .purple: return UIColor(red: 0.45, green: 0.22, blue: 0.72, alpha: 1)
        case .pink: return UIColor(red: 0.78, green: 0.20, blue: 0.44, alpha: 1)
        }
    }
}
