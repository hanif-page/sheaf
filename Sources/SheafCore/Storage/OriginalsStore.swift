import Foundation

public struct DocumentOriginalsManifest: Codable, Equatable, Sendable {
    public var documentID: String
    public var settings: ScanSettings
    public var pages: [PageItem]

    public init(documentID: String, settings: ScanSettings = ScanSettings(), pages: [PageItem] = []) {
        self.documentID = documentID
        self.settings = settings
        self.pages = pages
    }
}

/// Hidden originals storage kept outside the visible Files app directory so color,
/// rotation, quality, and gallery re-crop edits stay lossless.
public final class OriginalsStore: @unchecked Sendable {
    public let rootURL: URL
    private let fm: FileManager

    public init(rootURL: URL, fileManager: FileManager = .default) {
        self.rootURL = rootURL
        self.fm = fileManager
        try? fm.createDirectory(at: rootURL, withIntermediateDirectories: true)
    }

    public func saveManifest(_ manifest: DocumentOriginalsManifest) throws {
        let dir = documentDirectory(for: manifest.documentID)
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(manifest)
        try data.write(to: dir.appendingPathComponent("manifest.json"), options: .atomic)
    }

    public func loadManifest(for documentID: String) throws -> DocumentOriginalsManifest? {
        let url = documentDirectory(for: documentID).appendingPathComponent("manifest.json")
        guard fm.fileExists(atPath: url.path) else { return nil }
        return try JSONDecoder().decode(DocumentOriginalsManifest.self, from: Data(contentsOf: url))
    }

    public func savePageImage(_ data: Data, documentID: String, pageID: UUID) throws {
        let dir = documentDirectory(for: documentID)
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        try data.write(to: pageImageURL(documentID: documentID, pageID: pageID), options: .atomic)
    }

    public func loadPageImage(documentID: String, pageID: UUID) -> Data? {
        try? Data(contentsOf: pageImageURL(documentID: documentID, pageID: pageID))
    }

    public func deleteDocumentOriginals(for documentID: String) throws {
        let dir = documentDirectory(for: documentID)
        if fm.fileExists(atPath: dir.path) {
            try fm.removeItem(at: dir)
        }
    }

    private func documentDirectory(for documentID: String) -> URL {
        let safe = documentID
            .replacingOccurrences(of: "/", with: "__")
            .replacingOccurrences(of: ":", with: "_")
        return rootURL.appendingPathComponent(safe, isDirectory: true)
    }

    private func pageImageURL(documentID: String, pageID: UUID) -> URL {
        documentDirectory(for: documentID).appendingPathComponent("\(pageID.uuidString).jpg")
    }
}
