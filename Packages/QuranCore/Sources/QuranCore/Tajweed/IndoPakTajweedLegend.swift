import Foundation

public struct TajweedLegendEntry: Hashable, Sendable, Identifiable {
    public var id: String { rule.rawValue }
    public let rule: TajweedRule
    public let colourName: String
    /// sRGB hex without alpha, matching the commonly published Taj Company legend.
    public let hexColour: String
    public let notes: String

    public init(rule: TajweedRule, colourName: String, hexColour: String, notes: String) {
        self.rule = rule
        self.colourName = colourName
        self.hexColour = hexColour
        self.notes = notes
    }
}

public enum IndoPakTajweedLegend {
    public static let entries: [TajweedLegendEntry] = [
        TajweedLegendEntry(
            rule: .tafkhim,
            colourName: "Brown",
            hexColour: "8B5A2B",
            notes: "Heavy letters (Tafkhim), as listed on Taj Company colour-coded editions."
        ),
        TajweedLegendEntry(
            rule: .qalqalah,
            colourName: "Red",
            hexColour: "C0392B",
            notes: "Qalqalah letters ق ط ب ج د when the echoing rule applies."
        ),
        TajweedLegendEntry(
            rule: .ghunnah,
            colourName: "Orange",
            hexColour: "E67E22",
            notes: "Ghunnah / nasalisation held for two counts."
        ),
        TajweedLegendEntry(
            rule: .idgham,
            colourName: "Green",
            hexColour: "1E8449",
            notes: "Idgham. Finer idgham-with/without-ghunnah tags share this family until Qari review."
        ),
        TajweedLegendEntry(
            rule: .ikhfa,
            colourName: "Blue",
            hexColour: "2471A3",
            notes: "Ikhfa of noon sakinah or tanween."
        ),
        TajweedLegendEntry(
            rule: .ikhfaShafawi,
            colourName: "Pink",
            hexColour: "C71585",
            notes: "Ikhfa with meem sakinah (Ikhfa Shafawi)."
        ),
        TajweedLegendEntry(
            rule: .iqlab,
            colourName: "Orange",
            hexColour: "E67E22",
            notes: "Iqlab is grouped with ghunnah colours on many IndoPak legends; confirm against the licensed print."
        ),
        TajweedLegendEntry(
            rule: .maddLazim,
            colourName: "Dark red",
            hexColour: "7B241C",
            notes: "Madd lazim (typically 6 counts). Confirm against the licensed colour-coded edition."
        ),
        TajweedLegendEntry(
            rule: .maddMuttasil,
            colourName: "Red",
            hexColour: "C0392B",
            notes: "Obligatory madd. Some editions share red with Qalqalah; legend UI must stay edition-specific."
        ),
        TajweedLegendEntry(
            rule: .silent,
            colourName: "Grey",
            hexColour: "7F8C8D",
            notes: "Written but not pronounced when continuing (hamzat al-wasl, lam shamsiyyah, and similar)."
        ),
    ]

    public static func entry(for rule: TajweedRule) -> TajweedLegendEntry? {
        entries.first { $0.rule == rule }
            ?? entries.first { fallbackFamily(for: rule) == $0.rule }
    }

    private static func fallbackFamily(for rule: TajweedRule) -> TajweedRule {
        switch rule {
        case .idghamGhunnah, .idghamNoGhunnah: return .idgham
        case .maddTabii, .maddMunfasil, .maddAridLeen: return .maddMuttasil
        case .hamzatWasl, .lamShamsiyyah: return .silent
        default: return rule
        }
    }
}
