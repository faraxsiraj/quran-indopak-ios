import Foundation

/// Structural fixtures for unit tests.
///
/// These records contain **no Quranic Arabic**. Word `text` values are explicit
/// markers such as `FIXTURE_WORD_NOT_QURAN`. They must never be shown as Mushaf text.
public enum StructuralFixtures {
    public static let markerPrefix = "FIXTURE_WORD_NOT_QURAN"

    public static func markerText(for wordID: Int) -> String {
        "\(markerPrefix)#\(wordID)"
    }

    /// Builds a 548 × 16 layout whose ayah lines reference sequential fixture word IDs.
    /// Pages 1 uses a surah-name + basmallah header pattern for structural coverage;
    /// remaining pages are 16 ayah lines. This is not a reconstruction of the Taj layout.
    public static func makeTajLayoutPages() -> [MushafPage] {
        var pages: [MushafPage] = []
        var nextWordID = 1
        let spec = MushafLayoutSpec.tajCompany16Line

        for pageNumber in 1...spec.pageCount {
            var lines: [MushafLine] = []
            for lineNumber in 1...spec.linesPerPage {
                if pageNumber == 1 && lineNumber == 1 {
                    lines.append(
                        MushafLine(
                            pageNumber: pageNumber,
                            lineNumber: lineNumber,
                            lineType: .surahName,
                            alignment: .centered,
                            surahNumber: 1
                        )
                    )
                    continue
                }
                if pageNumber == 1 && lineNumber == 2 {
                    lines.append(
                        MushafLine(
                            pageNumber: pageNumber,
                            lineNumber: lineNumber,
                            lineType: .basmallah,
                            alignment: .centered
                        )
                    )
                    continue
                }
                let first = nextWordID
                let last = nextWordID + 3
                nextWordID = last + 1
                lines.append(
                    MushafLine(
                        pageNumber: pageNumber,
                        lineNumber: lineNumber,
                        lineType: .ayah,
                        alignment: lineNumber == spec.linesPerPage ? .centered : .justified,
                        firstWordID: first,
                        lastWordID: last
                    )
                )
            }
            pages.append(MushafPage(pageNumber: pageNumber, lines: lines))
        }
        return pages
    }

    public static func makeFixtureWords(upTo maxID: Int) -> [Word] {
        (1...maxID).map { id in
            Word(
                id: id,
                location: WordLocation(surah: 1, ayah: 1, word: id),
                text: markerText(for: id)
            )
        }
    }

    public static func maxWordID(in pages: [MushafPage]) -> Int {
        pages.flatMap(\.lines).compactMap(\.lastWordID).max() ?? 0
    }
}
