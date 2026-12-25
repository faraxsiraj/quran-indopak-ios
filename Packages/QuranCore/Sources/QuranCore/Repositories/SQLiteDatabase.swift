import Foundation
import CSQLite

enum SQLiteError: Error, Equatable {
    case openFailed(String)
    case prepareFailed(String)
    case stepFailed(String)
    case bindFailed(String)
}

/// Minimal SQLite wrapper. Quran text is opened read-only after ingest.
final class SQLiteDatabase: @unchecked Sendable {
    private var handle: OpaquePointer?
    private let lock = NSLock()

    init(path: String, readOnly: Bool = true) throws {
        var db: OpaquePointer?
        let flags = readOnly ? SQLITE_OPEN_READONLY : (SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE)
        let result = sqlite3_open_v2(path, &db, flags, nil)
        guard result == SQLITE_OK, let db else {
            let message = db.flatMap { String(cString: sqlite3_errmsg($0)) } ?? "unknown"
            if let db { sqlite3_close(db) }
            throw SQLiteError.openFailed(message)
        }
        handle = db
        sqlite3_exec(db, "PRAGMA foreign_keys = ON;", nil, nil, nil)
        sqlite3_exec(db, "PRAGMA query_only = \(readOnly ? "ON" : "OFF");", nil, nil, nil)
    }

    deinit {
        if let handle {
            sqlite3_close(handle)
        }
    }

    func query(_ sql: String, bind: [SQLiteValue] = []) throws -> [[String: SQLiteValue]] {
        lock.lock()
        defer { lock.unlock() }
        guard let handle else { throw SQLiteError.openFailed("closed") }

        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(handle, sql, -1, &statement, nil) == SQLITE_OK, let statement else {
            throw SQLiteError.prepareFailed(String(cString: sqlite3_errmsg(handle)))
        }
        defer { sqlite3_finalize(statement) }

        for (index, value) in bind.enumerated() {
            try value.bind(to: statement, index: Int32(index + 1))
        }

        var rows: [[String: SQLiteValue]] = []
        while true {
            let step = sqlite3_step(statement)
            if step == SQLITE_ROW {
                var row: [String: SQLiteValue] = [:]
                let count = sqlite3_column_count(statement)
                for i in 0..<count {
                    let name = String(cString: sqlite3_column_name(statement, i))
                    row[name] = SQLiteValue(statement: statement, index: i)
                }
                rows.append(row)
            } else if step == SQLITE_DONE {
                break
            } else {
                throw SQLiteError.stepFailed(String(cString: sqlite3_errmsg(handle)))
            }
        }
        return rows
    }

    func execute(_ sql: String) throws {
        lock.lock()
        defer { lock.unlock() }
        guard let handle else { throw SQLiteError.openFailed("closed") }
        var errorMessage: UnsafeMutablePointer<CChar>?
        let result = sqlite3_exec(handle, sql, nil, nil, &errorMessage)
        if result != SQLITE_OK {
            let message = errorMessage.map { String(cString: $0) } ?? "exec failed"
            sqlite3_free(errorMessage)
            throw SQLiteError.stepFailed(message)
        }
    }
}

enum SQLiteValue: Equatable {
    case null
    case int(Int64)
    case double(Double)
    case text(String)
    case blob(Data)

    init(statement: OpaquePointer, index: Int32) {
        switch sqlite3_column_type(statement, index) {
        case SQLITE_INTEGER:
            self = .int(sqlite3_column_int64(statement, index))
        case SQLITE_FLOAT:
            self = .double(sqlite3_column_double(statement, index))
        case SQLITE_TEXT:
            self = .text(String(cString: sqlite3_column_text(statement, index)))
        case SQLITE_BLOB:
            if let bytes = sqlite3_column_blob(statement, index) {
                let count = Int(sqlite3_column_bytes(statement, index))
                self = .blob(Data(bytes: bytes, count: count))
            } else {
                self = .blob(Data())
            }
        default:
            self = .null
        }
    }

    func bind(to statement: OpaquePointer, index: Int32) throws {
        let result: Int32
        switch self {
        case .null:
            result = sqlite3_bind_null(statement, index)
        case .int(let value):
            result = sqlite3_bind_int64(statement, index, value)
        case .double(let value):
            result = sqlite3_bind_double(statement, index, value)
        case .text(let value):
            result = sqlite3_bind_text(statement, index, value, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))
        case .blob(let data):
            result = data.withUnsafeBytes { buffer in
                sqlite3_bind_blob(statement, index, buffer.baseAddress, Int32(data.count), unsafeBitCast(-1, to: sqlite3_destructor_type.self))
            }
        }
        if result != SQLITE_OK {
            throw SQLiteError.bindFailed("index \(index)")
        }
    }

    var intValue: Int? {
        if case .int(let value) = self { return Int(value) }
        return nil
    }

    var stringValue: String? {
        if case .text(let value) = self { return value }
        return nil
    }
}
