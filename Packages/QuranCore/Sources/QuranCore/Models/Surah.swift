import Foundation

public enum RevelationPlace: String, Sendable, Codable, CaseIterable {
    case makkah
    case madinah
}

/// Bibliographic surah metadata. Names and ayah counts are catalog data, not verse text.
public struct Surah: Hashable, Sendable, Codable, Identifiable {
    public var id: Int { number }
    public let number: Int
    public let nameSimple: String
    public let nameArabic: String
    public let ayahCount: Int
    public let revelationPlace: RevelationPlace
    public let bismillahPre: Bool

    public init(
        number: Int,
        nameSimple: String,
        nameArabic: String,
        ayahCount: Int,
        revelationPlace: RevelationPlace,
        bismillahPre: Bool
    ) {
        self.number = number
        self.nameSimple = nameSimple
        self.nameArabic = nameArabic
        self.ayahCount = ayahCount
        self.revelationPlace = revelationPlace
        self.bismillahPre = bismillahPre
    }
}
