import SwiftUI

enum Character: String, CaseIterable, Codable, Identifiable {
    case duck
    case cat
    case dog

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .duck: return "말랑덕"
        case .cat:  return "포포"
        case .dog:  return "몽구"
        }
    }

    var baseAsset: String        { "\(rawValue)-base" }
    var eyesClosedAsset: String  { "\(rawValue)-eyes-closed" }
    var mouthOpenAsset: String   { "\(rawValue)-mouth-open" }
    var menubarAsset: String     { "\(rawValue)-menubar" }

    /// 시그니처 색 (디오라마 베이스 색에서 추출)
    var accentColor: Color {
        switch self {
        case .duck: return Color(red: 0.62, green: 0.92, blue: 0.85) // mint
        case .cat:  return Color(red: 1.00, green: 0.78, blue: 0.85) // pink
        case .dog:  return Color(red: 0.70, green: 0.87, blue: 0.96) // sky blue
        }
    }
}
