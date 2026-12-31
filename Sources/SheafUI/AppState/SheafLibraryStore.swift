#if os(iOS)
import Foundation
import Observation
import SheafCore

/// Shared observable app state backed directly by `SheafCore.DocumentStore`
/// and `RecentlyDeletedStore` (filesystem is the single source of truth).
@MainActor
@Observable
public final class SheafLibraryStore {
    public let documentStore: DocumentStore
    public let trashStore: RecentlyDeletedStore
    public let isUITesting: Bool

    public var folders: [FolderItem] = []
    public var documents: [DocumentItem] = []
    public var searchResults: [DocumentItem] = []
    public var trashItems: [TrashItem] = []

    public var sortOption: SortOption = .date
    public var sortOrder: SheafCore.SortOrder = .descending
    public var foldersOnTop: Bool = true
    public var searchQuery: String = ""
    public var recentSearches: [String] = ["bill", "passport"]

    public var newlySavedPath: String?
    public var toast: ToastState?
    public var lastTrashedID: UUID?

    public struct ToastState: Equatable, Sendable {
        public let message: String
        public let tone: ToastTone
        public let actionTitle: String?
    }

    public init(isUITesting: Bool = false) {
        self.isUITesting = isUITesting
        let fm = FileManager.default

        if isUITesting {
            let base = fm.temporaryDirectory.appendingPathComponent("sheaf-uitest-\(UUID().uuidString)", isDirectory: true)
            let docsURL = base.appendingPathComponent("Documents", isDirectory: true)
            let trashURL = base.appendingPathComponent("Trash", isDirectory: true)
            self.documentStore = DocumentStore(rootURL: docsURL)
            self.trashStore = RecentlyDeletedStore(documentsRootURL: docsURL, trashRootURL: trashURL)
            seedSampleData()
        } else {
            let docsURL = fm.urls(for: .documentDirectory, in: .userDomainMask).first
                ?? fm.temporaryDirectory.appendingPathComponent("SheafDocuments", isDirectory: true)
            let appSupport = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? fm.temporaryDirectory
            let trashURL = appSupport.appendingPathComponent("SheafTrash", isDirectory: true)
            self.documentStore = DocumentStore(rootURL: docsURL)
            self.trashStore = RecentlyDeletedStore(documentsRootURL: docsURL, trashRootURL: trashURL)
        }

        _ = try? trashStore.purgeExpired()
        reload()
    }

    public func reload(in folderPath: String = "") {
        folders = (try? documentStore.listFolders(in: folderPath)) ?? []
        documents = (try? documentStore.listDocuments(in: folderPath, sortBy: sortOption, order: sortOrder)) ?? []
        trashItems = (try? trashStore.listItems()) ?? []
        updateSearch()
    }

    public func documents(in folderPath: String) -> [DocumentItem] {
        (try? documentStore.listDocuments(in: folderPath, sortBy: sortOption, order: sortOrder)) ?? []
    }

    public func folders(in folderPath: String) -> [FolderItem] {
        (try? documentStore.listFolders(in: folderPath)) ?? []
    }

    public func updateSearch() {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            searchResults = []
            return
        }
        searchResults = (try? documentStore.searchDocuments(query: trimmed)) ?? []
    }

    public func recordRecentSearch(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        recentSearches.removeAll { $0.caseInsensitiveCompare(trimmed) == .orderedSame }
        recentSearches.insert(trimmed, at: 0)
        if recentSearches.count > 5 {
            recentSearches = Array(recentSearches.prefix(5))
        }
    }

    public func removeRecentSearch(_ query: String) {
        recentSearches.removeAll { $0 == query }
    }

    public func createFolder(named name: String, in parentPath: String = "") -> String? {
        do {
            try documentStore.createFolder(named: name, in: parentPath)
            reload(in: parentPath)
            showToast("Created folder \"\(name.trimmingCharacters(in: .whitespacesAndNewlines))\"", tone: .success)
            return nil
        } catch StorageError.invalidName(let message) {
            return message
        } catch {
            return "Could not create folder."
        }
    }

    public func renameDocument(at relativePath: String, to newTitle: String) -> String? {
        do {
            let updated = try documentStore.renameDocument(at: relativePath, to: newTitle)
            newlySavedPath = updated.relativePath
            reload()
            showToast("Renamed to \"\(updated.title)\"", tone: .success)
            return nil
        } catch StorageError.invalidName(let message) {
            return message
        } catch {
            return "Could not rename document."
        }
    }

    public func duplicateDocument(at relativePath: String, in folderPath: String = "") {
        do {
            let copy = try documentStore.duplicateDocument(at: relativePath)
            newlySavedPath = copy.relativePath
            reload(in: folderPath)
            showToast("Duplicated document", tone: .success)
        } catch {
            showToast("Could not duplicate document", tone: .error)
        }
    }

    public func moveItems(_ relativePaths: [String], toFolder destinationFolder: String) {
        var moved = 0
        for path in relativePaths {
            if (try? documentStore.moveItem(at: path, toFolder: destinationFolder)) != nil {
                moved += 1
            }
        }
        reload()
        let label = destinationFolder.isEmpty ? "Sheaf" : destinationFolder
        showToast("Moved \(moved) \(moved == 1 ? "item" : "items") to \(label)", tone: .success)
    }

    public func deleteItem(at relativePath: String, in folderPath: String = "") {
        do {
            let item = try trashStore.moveToTrash(relativePath: relativePath)
            lastTrashedID = item.id
            reload(in: folderPath)
            showToast("Moved to Recently Deleted", tone: .info, actionTitle: "Undo")
        } catch {
            showToast("Could not delete item", tone: .error)
        }
    }

    public func undoLastDelete() {
        guard let id = lastTrashedID else { return }
        lastTrashedID = nil
        _ = try? trashStore.restore(id: id)
        toast = nil
        reload()
    }

    public func restoreTrashItem(id: UUID) {
        _ = try? trashStore.restore(id: id)
        reload()
        showToast("Restored item", tone: .success)
    }

    public func restoreAllTrash() {
        for item in trashItems {
            _ = try? trashStore.restore(id: item.id)
        }
        reload()
        showToast("Restored all items", tone: .success)
    }

    public func deleteTrashForever(id: UUID) {
        try? trashStore.deleteForever(id: id)
        reload()
    }

    public func deleteAllTrashForever() {
        for item in trashItems {
            try? trashStore.deleteForever(id: item.id)
        }
        reload()
        showToast("Emptied Recently Deleted", tone: .info)
    }

    public func allDestinationFolders() -> [FolderItem] {
        (try? documentStore.listFolders(in: "")) ?? []
    }

    public func formatBytes(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }

    public func showToast(_ message: String, tone: ToastTone, actionTitle: String? = nil) {
        toast = ToastState(message: message, tone: tone, actionTitle: actionTitle)
    }

    public func dismissToast() {
        toast = nil
    }

    private func seedSampleData() {
        _ = try? documentStore.createFolder(named: "Receipts")
        _ = try? documentStore.createFolder(named: "Tax 2026")
        _ = try? documentStore.createFolder(named: "Home & Rental")

        let stub = Data("%PDF-1.4\n%Sheaf sample\n".utf8)
        _ = try? documentStore.savePDF(stub + Data(repeating: 0, count: 1200), named: "Scan 2026-12-23 10.30")
        _ = try? documentStore.savePDF(stub + Data(repeating: 0, count: 640), named: "Electricity Bill – December")
        _ = try? documentStore.savePDF(stub + Data(repeating: 0, count: 410), named: "Passport Copy")
        _ = try? documentStore.savePDF(stub + Data(repeating: 0, count: 6800), named: "Rental Agreement 2027")
        _ = try? documentStore.savePDF(stub + Data(repeating: 0, count: 1900), named: "Medical Lab Results")
        _ = try? documentStore.savePDF(stub + Data(repeating: 0, count: 2300), named: "Warranty – Washing Machine")
        _ = try? documentStore.savePDF(stub + Data(repeating: 0, count: 900), named: "Grocery 2026-12-20", in: "Receipts")
        _ = try? documentStore.savePDF(stub + Data(repeating: 0, count: 540), named: "Water Bill – November", in: "Home & Rental")

        if let trashed = try? documentStore.savePDF(stub, named: "Old Utility Receipt") {
            _ = try? trashStore.moveToTrash(
                relativePath: trashed.relativePath,
                now: Date().addingTimeInterval(-28 * 86_400)
            )
        }
    }
}
#endif
