import Foundation
import Testing
@testable import SheafCore

@Suite("Page Operations, Split & Merge Planners")
struct PageOperationsTests {
    @Test("PageEditor supports single and multi-selection reorder")
    func reorderPages() {
        let p1 = PageItem(source: .camera)
        let p2 = PageItem(source: .camera)
        let p3 = PageItem(source: .gallery)
        let pages = [p1, p2, p3]

        let single = PageEditor.movePage(pages, from: 2, to: 1)
        #expect(single.map(\.id) == [p1.id, p3.id, p2.id])

        let multi = PageEditor.movePages(pages, ids: [p1.id, p3.id], to: 1)
        #expect(multi.map(\.id) == [p2.id, p1.id, p3.id])
    }

    @Test("PageEditor rotates, changes color only on supported sources, and protects last page")
    func rotateColorDeleteGuard() throws {
        let cam = PageItem(source: .camera)
        let pdf = PageItem(source: .importedPDF)
        let pages = [cam, pdf]

        let rotated = PageEditor.rotate(pages, ids: [cam.id], by: 90)
        #expect(rotated[0].rotationDegrees == 90)
        #expect(rotated[1].rotationDegrees == 0)

        let recolored = PageEditor.setColorMode(rotated, ids: [cam.id, pdf.id], to: .blackAndWhite)
        #expect(recolored[0].colorMode == .blackAndWhite)
        #expect(recolored[1].colorMode == .color)

        let afterDelete = try PageEditor.delete(recolored, ids: [pdf.id])
        #expect(afterDelete.count == 1)

        #expect(throws: PageOperationError.mustRetainAtLeastOnePage) {
            _ = try PageEditor.delete(afterDelete, ids: [cam.id])
        }
    }

    @Test("SplitPlanner handles every page, selected pages, and overlapping ranges")
    func splitPlanner() throws {
        let every = SplitPlanner.everyPage(baseTitle: "Lease", totalPages: 3)
        #expect(every.map(\.title) == ["Lease – p1", "Lease – p2", "Lease – p3"])

        let selected = try SplitPlanner.selectedPages(baseTitle: "Lease", totalPages: 10, selectedIndices: [6, 1, 2])
        #expect(selected.pageIndices == [1, 2, 6])

        let overlap = [
            SplitRange(startPage: 1, endPage: 9),
            SplitRange(startPage: 9, endPage: 14),
        ]
        #expect(SplitPlanner.validate(ranges: overlap, totalPages: 14) == "Ranges overlap: page 9")

        let valid = [
            SplitRange(startPage: 1, endPage: 4, outputTitle: "Part A"),
            SplitRange(startPage: 5, endPage: 14),
        ]
        let outputs = try SplitPlanner.byRanges(baseTitle: "Lease", totalPages: 14, ranges: valid)
        #expect(outputs.count == 2)
        #expect(outputs[0].title == "Part A")
        #expect(outputs[0].pageIndices == [0, 1, 2, 3])
        #expect(outputs[1].title == "Lease – p5-14")
    }

    @Test("MergePlanner validates minimum count and sums total pages")
    func mergePlanner() throws {
        let d1 = DocumentItem(title: "A", relativePath: "A.pdf", pageCount: 3)
        let d2 = DocumentItem(title: "B", relativePath: "B.pdf", pageCount: 5)

        #expect(throws: PageOperationError.notEnoughDocumentsToMerge) {
            _ = try MergePlanner.plan(documents: [d1], title: "Out")
        }

        let plan = try MergePlanner.plan(documents: [d1, d2], title: "Combined", deleteOriginals: true)
        #expect(plan.totalPages == 8)
        #expect(plan.orderedDocumentPaths == ["A.pdf", "B.pdf"])
        #expect(plan.deleteOriginals)
    }
}
