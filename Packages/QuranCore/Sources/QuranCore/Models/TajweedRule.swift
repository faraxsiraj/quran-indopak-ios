import Foundation

/// IndoPak colour-coded Tajweed categories used by Taj Company style mushafs,
/// plus finer rule identifiers needed for annotation and Qari review.
///
/// Colour mapping follows the commonly published Taj Company legend
/// (Tafkhim brown, Qalqalah red, Ghunnah orange, Idgham green, Ikhfa blue,
/// Ikhfa Shafawi pink). Madd and silent categories are included so a licensed
/// scan pack or reviewed annotation set can express them. Exact print colours
/// vary by edition and must be confirmed against the licensed Mushaf.
public enum TajweedRule: String, Sendable, Codable, CaseIterable, Identifiable {
    case tafkhim
    case qalqalah
    case ghunnah
    case idgham
    case idghamGhunnah = "idgham_ghunnah"
    case idghamNoGhunnah = "idgham_no_ghunnah"
    case ikhfa
    case ikhfaShafawi = "ikhfa_shafawi"
    case iqlab
    case maddTabii = "madd_tabii"
    case maddMuttasil = "madd_muttasil"
    case maddMunfasil = "madd_munfasil"
    case maddLazim = "madd_lazim"
    case maddAridLeen = "madd_arid_leen"
    case silent
    case hamzatWasl = "hamzat_wasl"
    case lamShamsiyyah = "lam_shamsiyyah"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .tafkhim: return "Tafkhim"
        case .qalqalah: return "Qalqalah"
        case .ghunnah: return "Ghunnah"
        case .idgham: return "Idgham"
        case .idghamGhunnah: return "Idgham with ghunnah"
        case .idghamNoGhunnah: return "Idgham without ghunnah"
        case .ikhfa: return "Ikhfa"
        case .ikhfaShafawi: return "Ikhfa shafawi"
        case .iqlab: return "Iqlab"
        case .maddTabii: return "Madd tabii"
        case .maddMuttasil: return "Madd muttasil"
        case .maddMunfasil: return "Madd munfasil"
        case .maddLazim: return "Madd lazim"
        case .maddAridLeen: return "Madd arid / leen"
        case .silent: return "Silent"
        case .hamzatWasl: return "Hamzat al-wasl"
        case .lamShamsiyyah: return "Lam shamsiyyah"
        }
    }
}

public enum TajweedAnnotationSource: String, Sendable, Codable {
    /// Offsets authored against the IndoPak Nastaleeq script used by this app.
    case indopakNative
    /// Derived or algorithmically mapped highlights. Never treat as release-ready.
    case derivedAlgorithmic
    /// Imported from a licensed colour-coded Mushaf pack after review.
    case licensedMushafPack
}

public enum TajweedReviewStatus: String, Sendable, Codable {
    case pendingHafizReview
    case approved
    case rejected
}

public enum QuranScriptFamily: String, Sendable, Codable {
    case indopakNastaleeq
    /// Tanzil Uthmani (including the 2017 snapshot used by cpfair/quran-tajweed).
    case tanzilUthmani
}
