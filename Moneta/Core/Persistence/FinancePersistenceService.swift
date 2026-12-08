import Foundation

/// Errors raised by the local persistence layer.
enum PersistenceError: LocalizedError, Equatable {
    case directoryUnavailable
    case encodingFailed
    case decodingFailed
    case writeFailed

    var errorDescription: String? {
        switch self {
        case .directoryUnavailable:
            return "Unable to locate the local application support directory."
        case .encodingFailed:
            return "Failed to encode financial records for storage."
        case .decodingFailed:
            return "Stored financial data appears corrupted or unreadable."
        case .writeFailed:
            return "Unable to write financial data to disk."
        }
    }
}

/// Abstraction for persisting user financial records and preferences.
protocol FinancePersistenceProtocol {
    func loadPersonalSnapshot() throws -> FinanceSnapshot
    func savePersonalSnapshot(_ snapshot: FinanceSnapshot) throws
    func clearPersonalSnapshot() throws
    func loadPreferences() -> AppPreferences
    func savePreferences(_ preferences: AppPreferences)
}

/// File-backed atomic JSON persistence for personal ledger data and UserDefaults for preferences.
/// Demo data is never written to the personal ledger file.
final class FileFinancePersistenceService: FinancePersistenceProtocol {
    private let fileManager: FileManager
    private let userDefaults: UserDefaults
    private let storageDirectoryURL: URL?
    private let ledgerFileName = "personal_ledger.json"
    private let preferencesKey = "com.moneta.app.preferences"

    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }()

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    init(
        fileManager: FileManager = .default,
        userDefaults: UserDefaults = .standard,
        storageDirectoryURL: URL? = nil
    ) {
        self.fileManager = fileManager
        self.userDefaults = userDefaults
        self.storageDirectoryURL = storageDirectoryURL
    }

    private func resolveLedgerURL() throws -> URL {
        let baseDirectory: URL
        if let customURL = storageDirectoryURL {
            baseDirectory = customURL
        } else if let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            baseDirectory = appSupport.appendingPathComponent("Moneta", isDirectory: true)
        } else {
            throw PersistenceError.directoryUnavailable
        }

        if !fileManager.fileExists(atPath: baseDirectory.path) {
            try fileManager.createDirectory(at: baseDirectory, withIntermediateDirectories: true)
        }

        return baseDirectory.appendingPathComponent(ledgerFileName, isDirectory: false)
    }

    func loadPersonalSnapshot() throws -> FinanceSnapshot {
        let fileURL = try resolveLedgerURL()
        guard fileManager.fileExists(atPath: fileURL.path) else {
            return DemoDataProvider.makePersonalStarterSnapshot()
        }

        let data = try Data(contentsOf: fileURL)
        do {
            return try decoder.decode(FinanceSnapshot.self, from: data)
        } catch {
            throw PersistenceError.decodingFailed
        }
    }

    func savePersonalSnapshot(_ snapshot: FinanceSnapshot) throws {
        let fileURL = try resolveLedgerURL()
        let data: Data
        do {
            data = try encoder.encode(snapshot)
        } catch {
            throw PersistenceError.encodingFailed
        }

        do {
            try data.write(to: fileURL, options: [.atomic, .completeFileProtection])
        } catch {
            throw PersistenceError.writeFailed
        }
    }

    func clearPersonalSnapshot() throws {
        let fileURL = try resolveLedgerURL()
        if fileManager.fileExists(atPath: fileURL.path) {
            try fileManager.removeItem(at: fileURL)
        }
    }

    func loadPreferences() -> AppPreferences {
        guard let data = userDefaults.data(forKey: preferencesKey),
              let decoded = try? decoder.decode(AppPreferences.self, from: data) else {
            return AppPreferences()
        }
        return decoded
    }

    func savePreferences(_ preferences: AppPreferences) {
        if let data = try? encoder.encode(preferences) {
            userDefaults.set(data, forKey: preferencesKey)
        }
    }
}

/// In-memory persistence implementation for SwiftUI Previews and unit tests.
final class InMemoryFinancePersistenceService: FinancePersistenceProtocol {
    var personalSnapshot: FinanceSnapshot
    var preferences: AppPreferences

    init(
        personalSnapshot: FinanceSnapshot = DemoDataProvider.makePersonalStarterSnapshot(),
        preferences: AppPreferences = AppPreferences()
    ) {
        self.personalSnapshot = personalSnapshot
        self.preferences = preferences
    }

    func loadPersonalSnapshot() throws -> FinanceSnapshot {
        personalSnapshot
    }

    func savePersonalSnapshot(_ snapshot: FinanceSnapshot) throws {
        personalSnapshot = snapshot
    }

    func clearPersonalSnapshot() throws {
        personalSnapshot = DemoDataProvider.makePersonalStarterSnapshot()
    }

    func loadPreferences() -> AppPreferences {
        preferences
    }

    func savePreferences(_ preferences: AppPreferences) {
        self.preferences = preferences
    }
}
