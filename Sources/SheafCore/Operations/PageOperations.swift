import Foundation

public enum PageOperationError: Error, Equatable, Sendable {
    case mustRetainAtLeastOnePage
    case invalidRange(String)
    case overlappingPage(Int)
    case outOfBoundsPage(Int, totalPages: Int)
    case notEnoughDocumentsToMerge
}

public struct PageEditor {
    /// Moves the page at `fromIndex` to `toIndex`, keeping the array order consistent with drag-and-drop.
    public static func movePage(_ pages: [PageItem], from fromIndex: Int, to toIndex: Int) -> [PageItem] {
        guard pages.indices.contains(fromIndex), pages.indices.contains(toIndex), fromIndex != toIndex else {
            return pages
        }
        var copy = pages
        let item = copy.remove(at: fromIndex)
        copy.insert(item, at: toIndex)
        return copy
    }

    /// Moves all pages whose IDs are in `selectedIDs` together to `destinationIndex` (preserving relative order).
    public static func movePages(_ pages: [PageItem], ids selectedIDs: Set<UUID>, to destinationIndex: Int) -> [PageItem] {
        let moving = pages.filter { selectedIDs.contains($0.id) }
        guard !moving.isEmpty else { return pages }
        let remaining = pages.filter { !selectedIDs.contains($0.id) }
        let clamped = max(0, min(destinationIndex, remaining.count))
        var result = remaining
        result.insert(contentsOf: moving, at: clamped)
        return result
    }

    /// Rotates matching pages clockwise by `degrees` (typically 90).
    public static func rotate(_ pages: [PageItem], ids: Set<UUID>, by degrees: Int = 90) -> [PageItem] {
        pages.map { page in
            guard ids.contains(page.id) else { return page }
            var copy = page
            copy.rotationDegrees = ((page.rotationDegrees + degrees) % 360 + 360) % 360
            return copy
        }
    }

    /// Applies `mode` to matching pages (skipping imported PDF pages, which cannot change color mode).
    public static func setColorMode(_ pages: [PageItem], ids: Set<UUID>, to mode: ColorMode) -> [PageItem] {
        pages.map { page in
            guard ids.contains(page.id), page.source.canChangeColorMode else { return page }
            var copy = page
            copy.colorMode = mode
            return copy
        }
    }

    /// Removes matching pages while guaranteeing at least one page remains in the document.
    public static func delete(_ pages: [PageItem], ids: Set<UUID>) throws -> [PageItem] {
        let remaining = pages.filter { !ids.contains($0.id) }
        guard !remaining.isEmpty else {
            throw PageOperationError.mustRetainAtLeastOnePage
        }
        return remaining
    }
}

public struct SplitRange: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var startPage: Int // 1-based inclusive
    public var endPage: Int   // 1-based inclusive
    public var outputTitle: String

    public init(id: UUID = UUID(), startPage: Int, endPage: Int, outputTitle: String = "") {
        self.id = id
        self.startPage = startPage
        self.endPage = endPage
        self.outputTitle = outputTitle
    }
}

public struct SplitOutput: Equatable, Sendable {
    public let title: String
    public let pageIndices: [Int] // 0-based indices into source PDF

    public init(title: String, pageIndices: [Int]) {
        self.title = title
        self.pageIndices = pageIndices
    }
}

public enum SplitPlanner {
    /// Plans a single new document containing the selected 0-based page indices.
    public static func selectedPages(
        baseTitle: String,
        totalPages: Int,
        selectedIndices: [Int]
    ) throws -> SplitOutput {
        let sorted = Array(Set(selectedIndices)).sorted()
        guard !sorted.isEmpty else {
            throw PageOperationError.invalidRange("Select at least one page to split.")
        }
        for idx in sorted where idx < 0 || idx >= totalPages {
            throw PageOperationError.outOfBoundsPage(idx + 1, totalPages: totalPages)
        }
        return SplitOutput(title: "\(baseTitle) – Selected", pageIndices: sorted)
    }

    /// Plans one single-page document per page: `Rental Agreement 2027 – p1` ... `– p14`.
    public static func everyPage(baseTitle: String, totalPages: Int) -> [SplitOutput] {
        (0..<max(0, totalPages)).map { idx in
            SplitOutput(title: "\(baseTitle) – p\(idx + 1)", pageIndices: [idx])
        }
    }

    /// Validates user-defined 1-based ranges for bounds, order, and overlaps.
    public static func validate(ranges: [SplitRange], totalPages: Int) -> String? {
        guard !ranges.isEmpty else { return "Add at least one page range." }
        var seen = Set<Int>()
        for range in ranges {
            if range.startPage < 1 || range.endPage > totalPages {
                return "Pages must be between 1 and \(totalPages)."
            }
            if range.startPage > range.endPage {
                return "Invalid range: \(range.startPage)–\(range.endPage)"
            }
            for page in range.startPage...range.endPage {
                if !seen.insert(page).inserted {
                    return "Ranges overlap: page \(page)"
                }
            }
        }
        return nil
    }

    /// Converts validated 1-based ranges into concrete 0-based output plans.
    public static func byRanges(baseTitle: String, totalPages: Int, ranges: [SplitRange]) throws -> [SplitOutput] {
        if let error = validate(ranges: ranges, totalPages: totalPages) {
            throw PageOperationError.invalidRange(error)
        }
        return ranges.map { range in
            let fallback = "\(baseTitle) – p\(range.startPage)-\(range.endPage)"
            let trimmed = range.outputTitle.trimmingCharacters(in: .whitespacesAndNewlines)
            let title = trimmed.isEmpty ? fallback : trimmed
            return SplitOutput(
                title: title,
                pageIndices: Array((range.startPage - 1)...(range.endPage - 1))
            )
        }
    }
}

public struct MergePlan: Equatable, Sendable {
    public let title: String
    public let orderedDocumentPaths: [String]
    public let totalPages: Int
    public let deleteOriginals: Bool

    public init(title: String, orderedDocumentPaths: [String], totalPages: Int, deleteOriginals: Bool) {
        self.title = title
        self.orderedDocumentPaths = orderedDocumentPaths
        self.totalPages = totalPages
        self.deleteOriginals = deleteOriginals
    }
}

public enum MergePlanner {
    public static func defaultMergedTitle(for date: Date = Date(), calendar: Calendar = .current) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(
            format: "Merged %04d-%02d-%02d",
            components.year ?? 2026,
            components.month ?? 1,
            components.day ?? 1
        )
    }

    public static func plan(
        documents: [DocumentItem],
        title: String,
        deleteOriginals: Bool = false
    ) throws -> MergePlan {
        guard documents.count >= 2 else {
            throw PageOperationError.notEnoughDocumentsToMerge
        }
        let cleaned = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalTitle = cleaned.isEmpty ? defaultMergedTitle() : cleaned
        return MergePlan(
            title: finalTitle,
            orderedDocumentPaths: documents.map(\.relativePath),
            totalPages: documents.reduce(0) { $0 + max(0, $1.pageCount) },
            deleteOriginals: deleteOriginals
        )
    }
}
