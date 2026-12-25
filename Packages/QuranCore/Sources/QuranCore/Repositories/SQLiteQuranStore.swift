import Foundation

/// Read-only store over the ingested IndoPak SQLite bundle produced by `scripts/ingest_qul.py`.
public final class SQLiteQuranStore: QuranTextRepository, MushafLayoutRepository, TajweedAnnotationRepository, @unchecked Sendable {
    public let spec: MushafLayoutSpec
    public let availability: DataAvailability
    private let db: SQLiteDatabase

    public init(
        databaseURL: URL,
        spec: MushafLayoutSpec = .tajCompany16Line,
        availability: DataAvailability = .verifiedBundlePresent
    ) throws {
        self.spec = spec
        self.availability = availability
        self.db = try SQLiteDatabase(path: databaseURL.path, readOnly: true)
    }

    public func word(id: Int) throws -> Word? {
        let rows = try db.query(
            "SELECT id, word_key, surah, ayah, position, text FROM words WHERE id = ? LIMIT 1;",
            bind: [.int(Int64(id))]
        )
        return rows.first.flatMap(Self.word(from:))
    }

    public func words(ids: ClosedRange<Int>) throws -> [Word] {
        let rows = try db.query(
            "SELECT id, word_key, surah, ayah, position, text FROM words WHERE id BETWEEN ? AND ? ORDER BY id ASC;",
            bind: [.int(Int64(ids.lowerBound)), .int(Int64(ids.upperBound))]
        )
        return rows.compactMap(Self.word(from:))
    }

    public func ayah(_ key: VerseKey) throws -> Ayah? {
        let words = try words(forSurah: key.surah, ayah: key.ayah)
        guard !words.isEmpty else { return nil }
        let page = try pageNumber(containing: key)
        return Ayah(key: key, words: words, pageNumber: page)
    }

    public func words(forSurah surah: Int, ayah: Int) throws -> [Word] {
        let rows = try db.query(
            "SELECT id, word_key, surah, ayah, position, text FROM words WHERE surah = ? AND ayah = ? ORDER BY position ASC, id ASC;",
            bind: [.int(Int64(surah)), .int(Int64(ayah))]
        )
        return rows.compactMap(Self.word(from:))
    }

    public func page(_ number: Int) throws -> MushafPage? {
        let rows = try db.query(
            """
            SELECT page_number, line_number, line_type, is_centered, first_word_id, last_word_id, surah_number
            FROM pages WHERE page_number = ? ORDER BY line_number ASC;
            """,
            bind: [.int(Int64(number))]
        )
        guard !rows.isEmpty else { return nil }
        return MushafPage(pageNumber: number, lines: rows.compactMap(Self.line(from:)))
    }

    public func pageNumber(containing verse: VerseKey) throws -> Int? {
        let rows = try db.query(
            """
            SELECT MIN(p.page_number) AS page_number
            FROM pages p
            JOIN words w ON w.id BETWEEN p.first_word_id AND p.last_word_id
            WHERE p.line_type = 'ayah' AND w.surah = ? AND w.ayah = ?;
            """,
            bind: [.int(Int64(verse.surah)), .int(Int64(verse.ayah))]
        )
        return rows.first?["page_number"]?.intValue
    }

    public func allPages() throws -> [MushafPage] {
        var pages: [MushafPage] = []
        pages.reserveCapacity(spec.pageCount)
        for number in 1...spec.pageCount {
            if let page = try page(number) {
                pages.append(page)
            }
        }
        return pages
    }

    public func spans(for verse: VerseKey) throws -> [TajweedSpan] {
        let rows = try db.query(
            """
            SELECT surah, ayah, word_id, start_scalar, end_scalar, rule, script_family, source, review_status
            FROM tajweed_spans WHERE surah = ? AND ayah = ?;
            """,
            bind: [.int(Int64(verse.surah)), .int(Int64(verse.ayah))]
        )
        return rows.compactMap(Self.span(from:))
    }

    public func spans(forWordID wordID: Int) throws -> [TajweedSpan] {
        let rows = try db.query(
            """
            SELECT surah, ayah, word_id, start_scalar, end_scalar, rule, script_family, source, review_status
            FROM tajweed_spans WHERE word_id = ?;
            """,
            bind: [.int(Int64(wordID))]
        )
        return rows.compactMap(Self.span(from:))
    }

    public func info() throws -> (name: String, pages: Int, lines: Int, font: String)? {
        let rows = try db.query("SELECT name, number_of_pages, lines_per_page, font_name FROM info LIMIT 1;")
        guard let row = rows.first,
              let name = row["name"]?.stringValue,
              let pages = row["number_of_pages"]?.intValue,
              let lines = row["lines_per_page"]?.intValue,
              let font = row["font_name"]?.stringValue
        else {
            return nil
        }
        return (name, pages, lines, font)
    }

    private static func word(from row: [String: SQLiteValue]) -> Word? {
        guard let id = row["id"]?.intValue,
              let text = row["text"]?.stringValue,
              let surah = row["surah"]?.intValue,
              let ayah = row["ayah"]?.intValue
        else {
            return nil
        }
        let position = row["position"]?.intValue
            ?? WordLocation(parsing: row["word_key"]?.stringValue ?? "")?.word
            ?? 0
        return Word(id: id, location: WordLocation(surah: surah, ayah: ayah, word: position), text: text)
    }

    private static func line(from row: [String: SQLiteValue]) -> MushafLine? {
        guard let page = row["page_number"]?.intValue,
              let line = row["line_number"]?.intValue,
              let typeRaw = row["line_type"]?.stringValue,
              let lineType = MushafLineType(rawValue: typeRaw)
        else {
            return nil
        }
        let centered = (row["is_centered"]?.intValue ?? 0) == 1
        return MushafLine(
            pageNumber: page,
            lineNumber: line,
            lineType: lineType,
            alignment: centered ? .centered : .justified,
            firstWordID: row["first_word_id"]?.intValue,
            lastWordID: row["last_word_id"]?.intValue,
            surahNumber: row["surah_number"]?.intValue
        )
    }

    private static func span(from row: [String: SQLiteValue]) -> TajweedSpan? {
        guard let surah = row["surah"]?.intValue,
              let ayah = row["ayah"]?.intValue,
              let start = row["start_scalar"]?.intValue,
              let end = row["end_scalar"]?.intValue,
              let ruleRaw = row["rule"]?.stringValue,
              let rule = TajweedRule(rawValue: ruleRaw),
              let scriptRaw = row["script_family"]?.stringValue,
              let script = QuranScriptFamily(rawValue: scriptRaw),
              let sourceRaw = row["source"]?.stringValue,
              let source = TajweedAnnotationSource(rawValue: sourceRaw),
              let reviewRaw = row["review_status"]?.stringValue,
              let review = TajweedReviewStatus(rawValue: reviewRaw)
        else {
            return nil
        }
        return TajweedSpan(
            verseKey: VerseKey(surah: surah, ayah: ayah),
            wordID: row["word_id"]?.intValue,
            startScalar: start,
            endScalar: end,
            rule: rule,
            scriptFamily: script,
            source: source,
            reviewStatus: review
        )
    }
}
