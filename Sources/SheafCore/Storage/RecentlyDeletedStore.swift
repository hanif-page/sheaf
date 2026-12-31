import Foundation

public struct TrashItem: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public let name: String
    public let originalRelativePath: String
    public let isFolder: Bool
    public let deletedAt: Date
    public let byteSize: Int64

    public init(
        id: UUID = UUID(),
        name: String,
        originalRelativePath: String,
        isFolder: Bool,
        deletedAt: Date,
        byteSize: Int64
    ) {
        self.id = id
        self.name = name
        self.originalRelativePath = originalRelativePath
        self.isFolder = isFolder
        self.deletedAt = deletedAt
        self.byteSize = byteSize
    }

    public func daysRemaining(relativeTo now: Date = Date(), retentionDays: Int = 30) -> Int {
        let elapsedSeconds = max(0, now.timeIntervalSince(deletedAt))
        let elapsedDays = Int(elapsedSeconds / 86_400)
        return max(0, retentionDays - elapsedDays)
    }
}

/// Manages a hidden 30-day Recently Deleted bin outside the visible `Documents/` directory.
public final class RecentlyDeletedStore: @unchecked Sendable {
    public static let retentionDays = 30

    public let documentsRootURL: URL
    public let trashRootURL: URL
    private let manifestURL: URL
    private let fm: FileManager

    public init(documentsRootURL: URL, trashRootURL: URL, fileManager: FileManager = .default) {
        self.documentsRootURL = documentsRootURL
        self.trashRootURL = trashRootURL
        self.manifestURL = trashRootURL.appendingPathComponent("manifest.json")
        self.fm = fileManager
        try? fm.createDirectory(at: trashRootURL, withIntermediateDirectories: true)
    }

    public func listItems() throws -> [TrashItem] {
        try loadManifest().sorted { $0.deletedAt > $1.deletedAt }
    }

    @discardableResult
    public func moveToTrash(relativePath: String, now: Date = Date()) throws -> TrashItem {
        let source = documentsRootURL.appendingPathComponent(relativePath)
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: source.path, isDirectory: &isDir) else {
            throw StorageError.itemNotFound(relativePath)
        }
        let size = (try? fm.attributesOfItem(atPath: source.path)[.size] as? Int64) ?? 0

        let id = UUID()
        let entryDir = trashRootURL.appendingPathComponent(id.uuidString, isDirectory: true)
        try fm.createDirectory(at: entryDir, withIntermediateDirectories: true)
        let stored = entryDir.appendingPathComponent(source.lastPathComponent)
        try fm.moveItem(at: source, to: stored)

        let item = TrashItem(
            id: id,
            name: isDir.boolValue ? source.lastPathComponent : source.deletingPathExtension().lastPathComponent,
            originalRelativePath: relativePath,
            isFolder: isDir.boolValue,
            deletedAt: now,
            byteSize: size
        )
        var items = try loadManifest()
        items.append(item)
        try saveManifest(items)
        return item
    }

    @discardableResult
    public func restore(id: UUID) throws -> String {
        var items = try loadManifest()
        guard let index = items.firstIndex(where: { $0.id == id }) else {
            throw StorageError.itemNotFound(id.uuidString)
        }
        let item = items[index]
        let entryDir = trashRootURL.appendingPathComponent(item.id.uuidString, isDirectory: true)
        let storedName = (item.originalRelativePath as NSString).lastPathComponent
        let storedURL = entryDir.appendingPathComponent(storedName)

        var target = documentsRootURL.appendingPathComponent(item.originalRelativePath)
        let parentDir = target.deletingLastPathComponent()
        try fm.createDirectory(at: parentDir, withIntermediateDirectories: true)

        if fm.fileExists(atPath: target.path) {
            let ext = target.pathExtension
            let base = item.isFolder ? target.lastPathComponent : target.deletingPathExtension().lastPathComponent
            let siblings = (try? fm.contentsOfDirectory(atPath: parentDir.path)) ?? []
            let siblingNames = siblings.map { item.isFolder ? $0 : ($0 as NSString).deletingPathExtension }
            let unique = FileNameHelper.uniqueName(base: "\(base) Restored", existingNames: siblingNames)
            let finalName = ext.isEmpty || item.isFolder ? unique : "\(unique).\(ext)"
            target = parentDir.appendingPathComponent(finalName)
        }

        try fm.moveItem(at: storedURL, to: target)
        try? fm.removeItem(at: entryDir)
        items.remove(at: index)
        try saveManifest(items)

        let rootPath = documentsRootURL.standardizedFileURL.path
        let fullPath = target.standardizedFileURL.path
        let rel = fullPath.hasPrefix(rootPath) ? String(fullPath.dropFirst(rootPath.count)) : target.lastPathComponent
        return rel.hasPrefix("/") ? String(rel.dropFirst()) : rel
    }

    public func deleteForever(id: UUID) throws {
        var items = try loadManifest()
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        let entryDir = trashRootURL.appendingPathComponent(id.uuidString, isDirectory: true)
        try? fm.removeItem(at: entryDir)
        items.remove(at: index)
        try saveManifest(items)
    }

    @discardableResult
    public func purgeExpired(now: Date = Date()) throws -> Int {
        let items = try loadManifest()
        var kept: [TrashItem] = []
        var purged = 0
        for item in items {
            if item.daysRemaining(relativeTo: now, retentionDays: Self.retentionDays) == 0 {
                let entryDir = trashRootURL.appendingPathComponent(item.id.uuidString, isDirectory: true)
                try? fm.removeItem(at: entryDir)
                purged += 1
            } else {
                kept.append(item)
            }
        }
        try saveManifest(kept)
        return purged
    }

    private func loadManifest() throws -> [TrashItem] {
        guard fm.fileExists(atPath: manifestURL.path) else { return [] }
        let data = try Data(contentsOf: manifestURL)
        return try JSONDecoder().decode([TrashItem].self, from: data)
    }

    private func saveManifest(_ items: [TrashItem]) throws {
        let data = try JSONEncoder().encode(items)
        try data.write(to: manifestURL, options: .atomic)
    }
}
