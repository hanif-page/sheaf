import Foundation
import Testing
@testable import SheafCore

private actor MockDriveTransport: DriveTransport {
    var executed: [SyncAction] = []
    var shouldFail = false
    private var nextID = 1

    func perform(_ action: SyncAction, index: DriveSyncIndex) async throws -> String? {
        if shouldFail {
            throw NSError(domain: "MockDrive", code: 503)
        }
        executed.append(action)
        switch action {
        case .uploadFile, .createFolder:
            defer { nextID += 1 }
            return "drive-id-\(nextID)"
        default:
            return nil
        }
    }

    func setShouldFail(_ fail: Bool) {
        shouldFail = fail
    }
}

@Suite("One-Way Google Drive Mirror Sync")
struct SyncEngineTests {
    @Test("Uploads, renames, and moves mirror to Drive; local delete never deletes on Drive")
    func oneWayMirrorLifecycle() async throws {
        let stateURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("sheaf-sync-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: stateURL) }

        let transport = MockDriveTransport()
        let engine = DriveSyncEngine(transport: transport, stateURL: stateURL, allowsCellular: true)

        await engine.enqueueFileSaved(localPath: "Scan 1.pdf", folderPath: "")
        let first = await engine.drain(network: .wifi)
        #expect(first == SyncDrainSummary(completed: 1, failed: 0, remaining: 0))

        let id = await engine.index.fileIDsByPath["Scan 1.pdf"]
        #expect(id == "drive-id-1")

        await engine.enqueueFileRenamed(oldPath: "Scan 1.pdf", newPath: "Lease.pdf")
        let second = await engine.drain(network: .cellular)
        #expect(second.completed == 1)
        #expect(await engine.index.fileIDsByPath["Lease.pdf"] == "drive-id-1")

        // Local delete drops local tracking only and emits zero Drive actions
        let countBeforeDelete = await transport.executed.count
        await engine.handleLocalDeletion(localPath: "Lease.pdf")
        let third = await engine.drain(network: .wifi)
        #expect(third == SyncDrainSummary(completed: 0, failed: 0, remaining: 0))
        #expect(await transport.executed.count == countBeforeDelete)
        #expect(await engine.index.fileIDsByPath["Lease.pdf"] == nil)
    }

    @Test("Cellular policy and offline failures keep jobs queued for retry")
    func cellularAndRetryQueue() async throws {
        let transport = MockDriveTransport()
        let engine = DriveSyncEngine(transport: transport, allowsCellular: false)

        await engine.enqueueFileSaved(localPath: "Receipt.pdf", folderPath: "Receipts")
        let onCellular = await engine.drain(network: .cellular)
        #expect(onCellular == SyncDrainSummary(completed: 0, failed: 0, remaining: 1))

        await transport.setShouldFail(true)
        let failedDrain = await engine.drain(network: .wifi)
        #expect(failedDrain == SyncDrainSummary(completed: 0, failed: 1, remaining: 1))
        #expect(await engine.queue.first?.retryCount == 1)

        await transport.setShouldFail(false)
        let recovered = await engine.drain(network: .wifi)
        #expect(recovered == SyncDrainSummary(completed: 1, failed: 0, remaining: 0))
    }
}
