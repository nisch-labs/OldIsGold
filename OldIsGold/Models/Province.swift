import Foundation

enum Province: String, Codable, CaseIterable, Identifiable, Hashable {
    case koshi
    case madhesh
    case bagmati
    case gandaki
    case lumbini
    case karnali
    case sudurpashchim

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .koshi: return "Koshi"
        case .madhesh: return "Madhesh"
        case .bagmati: return "Bagmati"
        case .gandaki: return "Gandaki"
        case .lumbini: return "Lumbini"
        case .karnali: return "Karnali"
        case .sudurpashchim: return "Sudurpashchim"
        }
    }

    var subtitle: String {
        switch self {
        case .koshi: return "Province 1 · Biratnagar"
        case .madhesh: return "Province 2 · Janakpur"
        case .bagmati: return "Province 3 · Hetauda"
        case .gandaki: return "Province 4 · Pokhara"
        case .lumbini: return "Province 5 · Deukhuri"
        case .karnali: return "Province 6 · Birendranagar"
        case .sudurpashchim: return "Province 7 · Godawari"
        }
    }
}
