import Foundation

public enum DriveSyncState: Equatable, Sendable {
    case off
    case idle
    case pending
    case uploading(progress: Double)
    case synced(at: Date)
    case failed(message: String)
}

/// One-way mirror actions. Deleting on iPhone never deletes on Drive, so no delete action exists.
public enum SyncAction: Codable, Equatable, Sendable {
    case uploadFile(localPath: String, folderPath: String)
    case updateFile(localPath: String, driveFileID: String)
    case renameFile(oldPath: String, newPath: String, driveFileID: String)
    case moveFile(oldPath: String, newPath: String, targetFolderPath: String, driveFileID: String)
    case createFolder(localFolderPath: String)
    case renameFolder(oldFolderPath: String, newFolderPath: String, driveFolderID: String)
}

public struct SyncJob: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public let action: SyncAction
    public let enqueuedAt: Date
    public var retryCount: Int
    public var lastError: String?

    public init(
        id: UUID = UUID(),
        action: SyncAction,
        enqueuedAt: Date = Date(),
        retryCount: Int = 0,
        lastError: String? = nil
    ) {
        self.id = id
        self.action = action
        self.enqueuedAt = enqueuedAt
        self.retryCount = retryCount
        self.lastError = lastError
    }
}

public struct DriveSyncIndex: Codable, Equatable, Sendable {
    public var rootFolderName: String
    public var rootFolderID: String?
    public var fileIDsByPath: [String: String]
    public var folderIDsByPath: [String: String]
    public var lastSyncedAt: Date?

    public init(
        rootFolderName: String = "Sheaf Scans",
        rootFolderID: String? = nil,
        fileIDsByPath: [String: String] = [:],
        folderIDsByPath: [String: String] = [:],
        lastSyncedAt: Date? = nil
    ) {
        self.rootFolderName = rootFolderName
        self.rootFolderID = rootFolderID
        self.fileIDsByPath = fileIDsByPath
        self.folderIDsByPath = folderIDsByPath
        self.lastSyncedAt = lastSyncedAt
    }
}

public enum NetworkStatus: Equatable, Sendable {
    case offline
    case wifi
    case cellular

    public func canUpload(allowsCellular: Bool) -> Bool {
        switch self {
        case .offline: false
        case .wifi: true
        case .cellular: allowsCellular
        }
    }
}

/// Minimal transport boundary implemented with Google Drive REST v3 over URLSession in Stage 7.
public protocol DriveTransport: Sendable {
    func perform(_ action: SyncAction, index: DriveSyncIndex) async throws -> String?
}

public struct SyncDrainSummary: Equatable, Sendable {
    public let completed: Int
    public let failed: Int
    public let remaining: Int
}

/// Persists the one-way Drive sync index and retry queue, executing jobs in order when allowed.
public actor DriveSyncEngine {
    public private(set) var index: DriveSyncIndex
    public private(set) var queue: [SyncJob]
    public var allowsCellular: Bool

    private let stateURL: URL?
    private let transport: any DriveTransport

    private struct PersistedState: Codable {
        var index: DriveSyncIndex
        var queue: [SyncJob]
    }

    public init(
        transport: any DriveTransport,
        stateURL: URL? = nil,
        allowsCellular: Bool = true
    ) {
        self.transport = transport
        self.stateURL = stateURL
        self.allowsCellular = allowsCellular

        if let stateURL,
           let data = try? Data(contentsOf: stateURL),
           let loaded = try? JSONDecoder().decode(PersistedState.self, from: data) {
            self.index = loaded.index
            self.queue = loaded.queue
        } else {
            self.index = DriveSyncIndex()
            self.queue = []
        }
    }

    public func enqueueFileSaved(localPath: String, folderPath: String = "") {
        let action: SyncAction
        if let existingID = index.fileIDsByPath[localPath] {
            action = .updateFile(localPath: localPath, driveFileID: existingID)
        } else {
            action = .uploadFile(localPath: localPath, folderPath: folderPath)
        }
        queue.append(SyncJob(action: action))
        persist()
    }

    public func enqueueFileRenamed(oldPath: String, newPath: String) {
        guard let driveID = index.fileIDsByPath[oldPath] else {
            enqueueFileSaved(localPath: newPath, folderPath: parentFolder(of: newPath))
            return
        }
        queue.append(SyncJob(action: .renameFile(oldPath: oldPath, newPath: newPath, driveFileID: driveID)))
        persist()
    }

    public func enqueueFileMoved(oldPath: String, newPath: String, targetFolderPath: String) {
        guard let driveID = index.fileIDsByPath[oldPath] else {
            enqueueFileSaved(localPath: newPath, folderPath: targetFolderPath)
            return
        }
        queue.append(
            SyncJob(
                action: .moveFile(
                    oldPath: oldPath,
                    newPath: newPath,
                    targetFolderPath: targetFolderPath,
                    driveFileID: driveID
                )
            )
        )
        persist()
    }

    public func enqueueFolderCreated(_ folderPath: String) {
        queue.append(SyncJob(action: .createFolder(localFolderPath: folderPath)))
        persist()
    }

    /// Deliberate no-op: deleting a document or folder on iPhone never deletes it on Google Drive.
    public func handleLocalDeletion(localPath: String) {
        queue.removeAll { job in
            switch job.action {
            case .uploadFile(let path, _), .updateFile(let path, _):
                return path == localPath
            case .renameFile(_, let newPath, _), .moveFile(_, let newPath, _, _):
                return newPath == localPath
            case .createFolder, .renameFolder:
                return false
            }
        }
        index.fileIDsByPath.removeValue(forKey: localPath)
        persist()
    }

    public func drain(network: NetworkStatus, now: Date = Date()) async -> SyncDrainSummary {
        guard network.canUpload(allowsCellular: allowsCellular) else {
            return SyncDrainSummary(completed: 0, failed: 0, remaining: queue.count)
        }

        var completed = 0
        var failed = 0
        var remaining: [SyncJob] = []

        for var job in queue {
            do {
                let returnedID = try await transport.perform(job.action, index: index)
                applySuccess(action: job.action, returnedID: returnedID)
                completed += 1
            } catch {
                job.retryCount += 1
                job.lastError = String(describing: error)
                remaining.append(job)
                failed += 1
            }
        }

        queue = remaining
        if completed > 0 && failed == 0 {
            index.lastSyncedAt = now
        }
        persist()
        return SyncDrainSummary(completed: completed, failed: failed, remaining: queue.count)
    }

    private func applySuccess(action: SyncAction, returnedID: String?) {
        switch action {
        case .uploadFile(let localPath, _):
            if let returnedID { index.fileIDsByPath[localPath] = returnedID }
        case .updateFile:
            break
        case .renameFile(let oldPath, let newPath, let driveFileID):
            index.fileIDsByPath.removeValue(forKey: oldPath)
            index.fileIDsByPath[newPath] = driveFileID
        case .moveFile(let oldPath, let newPath, _, let driveFileID):
            index.fileIDsByPath.removeValue(forKey: oldPath)
            index.fileIDsByPath[newPath] = driveFileID
        case .createFolder(let localFolderPath):
            if let returnedID { index.folderIDsByPath[localFolderPath] = returnedID }
        case .renameFolder(let oldFolderPath, let newFolderPath, let driveFolderID):
            index.folderIDsByPath.removeValue(forKey: oldFolderPath)
            index.folderIDsByPath[newFolderPath] = driveFolderID
        }
    }

    private func parentFolder(of relativePath: String) -> String {
        let parent = (relativePath as NSString).deletingLastPathComponent
        return parent == "." ? "" : parent
    }

    private func persist() {
        guard let stateURL else { return }
        try? FileManager.default.createDirectory(
            at: stateURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        let data = try? JSONEncoder().encode(PersistedState(index: index, queue: queue))
        try? data?.write(to: stateURL, options: .atomic)
    }
}
