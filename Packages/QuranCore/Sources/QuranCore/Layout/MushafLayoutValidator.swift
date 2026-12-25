import Foundation

public enum LayoutValidationError: Error, Equatable, Sendable {
    case unexpectedPageCount(expected: Int, actual: Int)
    case unexpectedLinesPerPage(page: Int, expected: Int, actual: Int)
    case missingPage(Int)
    case duplicatePage(Int)
    case lineNumberOutOfRange(page: Int, line: Int)
    case duplicateLine(page: Int, line: Int)
    case ayahLineMissingWordRange(page: Int, line: Int)
    case invertedWordRange(page: Int, line: Int, first: Int, last: Int)
    case surahNameMissingSurah(page: Int, line: Int)
    case unknownWordID(Int)
    case wordIDsNotContiguous
}

public enum MushafLayoutValidator {
    public static func validate(
        pages: [MushafPage],
        spec: MushafLayoutSpec = .tajCompany16Line,
        knownWordIDs: Set<Int>? = nil
    ) throws {
        if pages.count != spec.pageCount {
            throw LayoutValidationError.unexpectedPageCount(expected: spec.pageCount, actual: pages.count)
        }

        var seenPages = Set<Int>()
        var referencedWordIDs = Set<Int>()

        for page in pages.sorted(by: { $0.pageNumber < $1.pageNumber }) {
            if page.pageNumber < 1 || page.pageNumber > spec.pageCount {
                throw LayoutValidationError.missingPage(page.pageNumber)
            }
            if !seenPages.insert(page.pageNumber).inserted {
                throw LayoutValidationError.duplicatePage(page.pageNumber)
            }
            if page.lines.count != spec.linesPerPage {
                throw LayoutValidationError.unexpectedLinesPerPage(
                    page: page.pageNumber,
                    expected: spec.linesPerPage,
                    actual: page.lines.count
                )
            }

            var seenLines = Set<Int>()
            for line in page.lines {
                if line.lineNumber < 1 || line.lineNumber > spec.linesPerPage {
                    throw LayoutValidationError.lineNumberOutOfRange(page: page.pageNumber, line: line.lineNumber)
                }
                if !seenLines.insert(line.lineNumber).inserted {
                    throw LayoutValidationError.duplicateLine(page: page.pageNumber, line: line.lineNumber)
                }

                switch line.lineType {
                case .ayah:
                    guard let first = line.firstWordID, let last = line.lastWordID else {
                        throw LayoutValidationError.ayahLineMissingWordRange(page: page.pageNumber, line: line.lineNumber)
                    }
                    if first > last {
                        throw LayoutValidationError.invertedWordRange(
                            page: page.pageNumber,
                            line: line.lineNumber,
                            first: first,
                            last: last
                        )
                    }
                    for wordID in first...last {
                        referencedWordIDs.insert(wordID)
                        if let knownWordIDs, !knownWordIDs.contains(wordID) {
                            throw LayoutValidationError.unknownWordID(wordID)
                        }
                    }
                case .surahName:
                    if line.surahNumber == nil {
                        throw LayoutValidationError.surahNameMissingSurah(page: page.pageNumber, line: line.lineNumber)
                    }
                case .basmallah:
                    break
                }
            }
        }

        for pageNumber in 1...spec.pageCount where !seenPages.contains(pageNumber) {
            throw LayoutValidationError.missingPage(pageNumber)
        }

        if let knownWordIDs, !referencedWordIDs.isEmpty {
            let minID = referencedWordIDs.min()!
            let maxID = referencedWordIDs.max()!
            if referencedWordIDs.count != (maxID - minID + 1) {
                throw LayoutValidationError.wordIDsNotContiguous
            }
            if !knownWordIDs.isSuperset(of: referencedWordIDs) {
                throw LayoutValidationError.unknownWordID(referencedWordIDs.subtracting(knownWordIDs).min() ?? -1)
            }
        }
    }
}
