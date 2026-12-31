import Foundation

public enum StorageError: Error, Equatable, Sendable {
    case invalidName(String)
    case itemNotFound(String)
    case destinationExists(String)
}

/// Filesystem-backed document and folder store rooted at the user-visible Sheaf `Documents/` directory.
public final class DocumentStore: @unchecked Sendable {
    public let rootURL: URL
    private let fm: FileManager

    public init(rootURL: URL, fileManager: FileManager = .default) {
        self.rootURL = rootURL
        self.fm = fileManager
        try? fm.createDirectory(at: rootURL, withIntermediateDirectories: true)
    }

    public func listFolders(in folderPath: String = "") throws -> [FolderItem] {
        let dir = url(for: folderPath)
        guard fm.fileExists(atPath: dir.path) else { return [] }
        let urls = try fm.contentsOfDirectory(
            at: dir,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        )

        var folders: [FolderItem] = []
        for item in urls {
            let values = try item.resourceValues(forKeys: [.isDirectoryKey])
            guard values.isDirectory == true else { continue }
            let rel = relativePath(for: item)
            let count = (try? countVisibleItems(at: item)) ?? 0
            folders.append(FolderItem(name: item.lastPathComponent, relativePath: rel, itemCount: count))
        }
        return folders.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    public func listDocuments(
        in folderPath: String = "",
        sortBy: SortOption = .date,
        order: SortOrder = .descending
    ) throws -> [DocumentItem] {
        let dir = url(for: folderPath)
        guard fm.fileExists(atPath: dir.path) else { return [] }
        let urls = try fm.contentsOfDirectory(
            at: dir,
            includingPropertiesForKeys: [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey],
            options: [.skipsHiddenFiles]
        )

        var docs: [DocumentItem] = []
        for item in urls where item.pathExtension.lowercased() == "pdf" {
            let values = try item.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey])
            guard values.isRegularFile == true else { continue }
            let title = item.deletingPathExtension().lastPathComponent
            docs.append(
                DocumentItem(
                    title: title,
                    relativePath: relativePath(for: item),
                    folderPath: folderPath,
                    pageCount: 0,
                    byteSize: Int64(values.fileSize ?? 0),
                    modifiedAt: values.contentModificationDate ?? Date()
                )
            )
        }
        return Self.sort(docs, by: sortBy, order: order)
    }

    public func searchDocuments(query: String) throws -> [DocumentItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        guard let enumerator = fm.enumerator(
            at: rootURL,
            includingPropertiesForKeys: [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey],
            options: [.skipsHiddenFiles]
        ) else {
            return []
        }

        var matches: [DocumentItem] = []
        for case let item as URL in enumerator {
            guard item.pathExtension.lowercased() == "pdf" else { continue }
            let title = item.deletingPathExtension().lastPathComponent
            guard title.localizedCaseInsensitiveContains(trimmed) else { continue }
            let values = try item.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey])
            let rel = relativePath(for: item)
            let parent = (rel as NSString).deletingLastPathComponent
            let folderPath = parent == "." ? "" : parent
            matches.append(
                DocumentItem(
                    title: title,
                    relativePath: rel,
                    folderPath: folderPath,
                    pageCount: 0,
                    byteSize: Int64(values.fileSize ?? 0),
                    modifiedAt: values.contentModificationDate ?? Date()
                )
            )
        }
        return Self.sort(matches, by: .date, order: .descending)
    }

    @discardableResult
    public func createFolder(named rawName: String, in parentPath: String = "") throws -> FolderItem {
        let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        let existing = try listFolders(in: parentPath).map(\.name)
        if let err = FileNameHelper.validate(name, existingNames: existing, kind: "folder") {
            throw StorageError.invalidName(err)
        }
        let target = url(for: parentPath).appendingPathComponent(name, isDirectory: true)
        try fm.createDirectory(at: target, withIntermediateDirectories: true)
        return FolderItem(name: name, relativePath: relativePath(for: target), itemCount: 0)
    }

    @discardableResult
    public func savePDF(_ data: Data, named rawTitle: String, in folderPath: String = "") throws -> DocumentItem {
        let title = rawTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let existing = try listDocuments(in: folderPath).map(\.title)
        if let err = FileNameHelper.validate(title, existingNames: existing, kind: "document") {
            throw StorageError.invalidName(err)
        }
        let dir = url(for: folderPath)
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        let target = dir.appendingPathComponent("\(title).pdf")
        try data.write(to: target, options: .atomic)
        return DocumentItem(
            title: title,
            relativePath: relativePath(for: target),
            folderPath: folderPath,
            pageCount: 0,
            byteSize: Int64(data.count),
            modifiedAt: Date()
        )
    }

    @discardableResult
    public func renameDocument(at relativePath: String, to rawNewTitle: String) throws -> DocumentItem {
        let source = url(for: relativePath)
        guard fm.fileExists(atPath: source.path) else { throw StorageError.itemNotFound(relativePath) }

        let parentRel = (relativePath as NSString).deletingLastPathComponent
        let folderPath = parentRel == "." ? "" : parentRel
        let currentTitle = source.deletingPathExtension().lastPathComponent
        let newTitle = rawNewTitle.trimmingCharacters(in: .whitespacesAndNewlines)

        let existing = try listDocuments(in: folderPath)
            .map(\.title)
            .filter { $0.compare(currentTitle, options: .caseInsensitive) != .orderedSame }
        if let err = FileNameHelper.validate(newTitle, existingNames: existing, kind: "document") {
            throw StorageError.invalidName(err)
        }

        let target = source.deletingLastPathComponent().appendingPathComponent("\(newTitle).pdf")
        try fm.moveItem(at: source, to: target)
        let attrs = try fm.attributesOfItem(atPath: target.path)
        return DocumentItem(
            title: newTitle,
            relativePath: self.relativePath(for: target),
            folderPath: folderPath,
            byteSize: (attrs[.size] as? Int64) ?? 0,
            modifiedAt: (attrs[.modificationDate] as? Date) ?? Date()
        )
    }

    @discardableResult
    public func duplicateDocument(at relativePath: String) throws -> DocumentItem {
        let source = url(for: relativePath)
        guard fm.fileExists(atPath: source.path) else { throw StorageError.itemNotFound(relativePath) }

        let parentRel = (relativePath as NSString).deletingLastPathComponent
        let folderPath = parentRel == "." ? "" : parentRel
        let base = source.deletingPathExtension().lastPathComponent
        let existing = try listDocuments(in: folderPath).map(\.title)
        let uniqueTitle = FileNameHelper.uniqueName(base: "\(base) Copy", existingNames: existing)

        let target = source.deletingLastPathComponent().appendingPathComponent("\(uniqueTitle).pdf")
        try fm.copyItem(at: source, to: target)
        let attrs = try fm.attributesOfItem(atPath: target.path)
        return DocumentItem(
            title: uniqueTitle,
            relativePath: self.relativePath(for: target),
            folderPath: folderPath,
            byteSize: (attrs[.size] as? Int64) ?? 0,
            modifiedAt: (attrs[.modificationDate] as? Date) ?? Date()
        )
    }

    @discardableResult
    public func moveItem(at relativePath: String, toFolder destinationFolder: String) throws -> String {
        let source = url(for: relativePath)
        guard fm.fileExists(atPath: source.path) else { throw StorageError.itemNotFound(relativePath) }
        let destDir = url(for: destinationFolder)
        try fm.createDirectory(at: destDir, withIntermediateDirectories: true)
        let target = destDir.appendingPathComponent(source.lastPathComponent)
        if fm.fileExists(atPath: target.path) {
            throw StorageError.destinationExists(self.relativePath(for: target))
        }
        try fm.moveItem(at: source, to: target)
        return self.relativePath(for: target)
    }

    public func totalByteSize() throws -> Int64 {
        guard let enumerator = fm.enumerator(
            at: rootURL,
            includingPropertiesForKeys: [.isRegularFileKey, .fileSizeKey],
            options: [.skipsHiddenFiles]
        ) else {
            return 0
        }
        var total: Int64 = 0
        for case let item as URL in enumerator {
            let values = try item.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
            if values.isRegularFile == true {
                total += Int64(values.fileSize ?? 0)
            }
        }
        return total
    }

    public func url(for relativePath: String) -> URL {
        relativePath.isEmpty ? rootURL : rootURL.appendingPathComponent(relativePath)
    }

    private func relativePath(for fileURL: URL) -> String {
        let rootPath = rootURL.standardizedFileURL.path
        let fullPath = fileURL.standardizedFileURL.path
        guard fullPath.hasPrefix(rootPath) else { return fileURL.lastPathComponent }
        let trimmed = String(fullPath.dropFirst(rootPath.count))
        return trimmed.hasPrefix("/") ? String(trimmed.dropFirst()) : trimmed
    }

    private func countVisibleItems(at directoryURL: URL) throws -> Int {
        try fm.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ).count
    }

    public static func sort(_ docs: [DocumentItem], by option: SortOption, order: SortOrder) -> [DocumentItem] {
        docs.sorted { lhs, rhs in
            let comparison: ComparisonResult
            switch option {
            case .date:
                comparison = lhs.modifiedAt.compare(rhs.modifiedAt)
            case .name:
                comparison = lhs.title.localizedCaseInsensitiveCompare(rhs.title)
            case .size:
                if lhs.byteSize == rhs.byteSize {
                    comparison = lhs.title.localizedCaseInsensitiveCompare(rhs.title)
                } else {
                    comparison = lhs.byteSize < rhs.byteSize ? .orderedAscending : .orderedDescending
                }
            }
            return order == .ascending ? comparison == .orderedAscending : comparison == .orderedDescending
        }
    }
}
