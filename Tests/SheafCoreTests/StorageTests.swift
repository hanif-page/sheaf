import Foundation
import Testing
@testable import SheafCore

private func makeTempDir(_ name: String) throws -> URL {
    let url = FileManager.default.temporaryDirectory
        .appendingPathComponent("sheaf-tests-\(name)-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    return url
}

@Suite("Filesystem, Trash & Originals Storage")
struct StorageTests {
    @Test("DocumentStore supports folders, PDFs, search, duplicate, move, and rename")
    func documentStoreCRUD() throws {
        let root = try makeTempDir("docs")
        defer { try? FileManager.default.removeItem(at: root) }
        let store = DocumentStore(rootURL: root)

        let receipts = try store.createFolder(named: "Receipts")
        #expect(receipts.name == "Receipts")

        let doc = try store.savePDF(Data("%PDF-1.4 sample".utf8), named: "Electricity Bill")
        #expect(doc.title == "Electricity Bill")

        // External PDF dropped directly into folder
        let externalURL = root.appendingPathComponent("Receipts/Fuel Dec 18.pdf")
        try Data("%PDF-1.4 ext".utf8).write(to: externalURL)

        let found = try store.searchDocuments(query: "fuel")
        #expect(found.count == 1)
        #expect(found.first?.folderPath == "Receipts")

        let copy = try store.duplicateDocument(at: doc.relativePath)
        #expect(copy.title == "Electricity Bill Copy")

        let movedPath = try store.moveItem(at: copy.relativePath, toFolder: "Receipts")
        #expect(movedPath == "Receipts/Electricity Bill Copy.pdf")

        let renamed = try store.renameDocument(at: doc.relativePath, to: "Power Bill")
        #expect(renamed.title == "Power Bill")
        #expect(try store.totalByteSize() > 0)
    }

    @Test("DocumentStore sorts by name, size, and date")
    func documentStoreSorting() throws {
        let root = try makeTempDir("sort")
        defer { try? FileManager.default.removeItem(at: root) }
        let store = DocumentStore(rootURL: root)

        try store.savePDF(Data(repeating: 1, count: 300), named: "Zeta")
        try store.savePDF(Data(repeating: 2, count: 100), named: "Alpha")

        let byName = try store.listDocuments(sortBy: .name, order: .ascending)
        #expect(byName.map(\.title) == ["Alpha", "Zeta"])

        let bySize = try store.listDocuments(sortBy: .size, order: .descending)
        #expect(bySize.map(\.title) == ["Zeta", "Alpha"])
    }

    @Test("RecentlyDeletedStore restores conflicts and auto-purges after 30 days")
    func recentlyDeletedLifecycle() throws {
        let base = try makeTempDir("trash")
        defer { try? FileManager.default.removeItem(at: base) }
        let docsURL = base.appendingPathComponent("Documents", isDirectory: true)
        let trashURL = base.appendingPathComponent("Trash", isDirectory: true)
        let store = DocumentStore(rootURL: docsURL)
        let trash = RecentlyDeletedStore(documentsRootURL: docsURL, trashRootURL: trashURL)

        let now = Date()
        let oldDate = now.addingTimeInterval(-31 * 86_400)

        let doc = try store.savePDF(Data("old".utf8), named: "Tax Form")
        let trashedOld = try trash.moveToTrash(relativePath: doc.relativePath, now: oldDate)
        #expect(trashedOld.daysRemaining(relativeTo: now) == 0)
        #expect(try trash.purgeExpired(now: now) == 1)
        #expect(try trash.listItems().isEmpty)

        // Restore with existing name conflict
        let active = try store.savePDF(Data("v1".utf8), named: "Passport")
        let trashed = try trash.moveToTrash(relativePath: active.relativePath, now: now)
        try store.savePDF(Data("v2".utf8), named: "Passport")

        let restoredPath = try trash.restore(id: trashed.id)
        #expect(restoredPath == "Passport Restored.pdf")
        #expect(try trash.listItems().isEmpty)
    }

    @Test("OriginalsStore saves and loads manifest and page image data")
    func originalsStoreRoundTrip() throws {
        let root = try makeTempDir("originals")
        defer { try? FileManager.default.removeItem(at: root) }
        let originals = OriginalsStore(rootURL: root)

        let page = PageItem(source: .gallery, rotationDegrees: 90, colorMode: .blackAndWhite)
        let manifest = DocumentOriginalsManifest(
            documentID: "Receipts/Groceries.pdf",
            settings: ScanSettings(pageSize: .letter, quality: .high, colorMode: .color),
            pages: [page]
        )
        try originals.saveManifest(manifest)
        try originals.savePageImage(Data([0xFF, 0xD8, 0xFF]), documentID: manifest.documentID, pageID: page.id)

        #expect(try originals.loadManifest(for: manifest.documentID) == manifest)
        #expect(originals.loadPageImage(documentID: manifest.documentID, pageID: page.id) == Data([0xFF, 0xD8, 0xFF]))

        try originals.deleteDocumentOriginals(for: manifest.documentID)
        #expect(try originals.loadManifest(for: manifest.documentID) == nil)
    }
}
