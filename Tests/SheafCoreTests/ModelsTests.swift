import Foundation
import Testing
@testable import SheafCore

@Suite("Models, Geometry & Naming")
struct ModelsTests {
    @Test("Standard and custom page dimensions match spec")
    func pageDimensions() {
        #expect(PageSize.a4.pointDimensions == PageDimensions(widthPoints: 595, heightPoints: 842))
        #expect(PageSize.letter.pointDimensions == PageDimensions(widthPoints: 612, heightPoints: 792))
        #expect(PageSize.original.pointDimensions == nil)

        let custom = PageSize.custom(width: 210, height: 297, unit: .millimeters)
        let dims = custom.pointDimensions
        #expect(dims != nil)
        if let dims {
            #expect(abs(dims.widthPoints - 595.27) < 0.5)
            #expect(abs(dims.heightPoints - 841.89) < 0.5)
        }
    }

    @Test("Custom page size enforces 50–600 mm bounds")
    func customSizeValidation() {
        #expect(PageSize.validateCustom(width: 210, height: 297, unit: .millimeters) == nil)
        #expect(PageSize.validateCustom(width: 49, height: 297, unit: .millimeters) == "Width must be between 50 and 600 mm")
        #expect(PageSize.validateCustom(width: 210, height: 601, unit: .millimeters) == "Height must be between 50 and 600 mm")
        #expect(PageSize.validateCustom(width: 8.5, height: 11, unit: .inches) == nil)
    }

    @Test("Fit rect preserves aspect ratio inside page margins")
    func fitRectGeometry() {
        let rect = PageSize.a4.fitRect(for: PageDimensions(widthPoints: 1000, heightPoints: 500), marginPoints: 20)
        #expect(abs(rect.width - 555) < 0.01)
        #expect(abs(rect.height - 277.5) < 0.01)
        #expect(abs(rect.x - 20) < 0.01)
        #expect(abs(rect.y - (842 - 277.5) / 2) < 0.01)

        let orig = PageSize.original.fitRect(for: PageDimensions(widthPoints: 400, heightPoints: 600))
        #expect(orig == ImageRect(x: 0, y: 0, width: 400, height: 600))
    }

    @Test("Default scan filename matches YYYY-MM-DD HH.mm format")
    func defaultScanName() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        let date = calendar.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 10, minute: 30))!
        #expect(FileNameHelper.defaultScanName(for: date, calendar: calendar) == "Scan 2026-12-23 10.30")
    }

    @Test("Filename validator rejects empty, invalid chars, and duplicates")
    func filenameValidation() {
        #expect(FileNameHelper.validate("   ") == "Name can't be empty.")
        #expect(FileNameHelper.validate("Bills/2026") == "Names can't contain / or :")
        #expect(FileNameHelper.validate("Time:10") == "Names can't contain / or :")
        #expect(FileNameHelper.validate("passport copy", existingNames: ["Passport Copy"]) == "A document with this name already exists.")
        #expect(FileNameHelper.validate("Receipt Dec", existingNames: ["Passport Copy"]) == nil)
        #expect(FileNameHelper.uniqueName(base: "Scan", existingNames: ["Scan", "Scan 2"]) == "Scan 3")
    }

    @Test("Page source capability matrix enforces VisionKit trade-offs")
    func pageSourceCapabilities() {
        #expect(PageSource.camera.canTrimCrop)
        #expect(!PageSource.camera.canFullRecrop)
        #expect(PageSource.camera.canChangeColorMode)

        #expect(PageSource.gallery.canTrimCrop)
        #expect(PageSource.gallery.canFullRecrop)
        #expect(PageSource.gallery.canChangeColorMode)

        #expect(!PageSource.importedPDF.canTrimCrop)
        #expect(!PageSource.importedPDF.canFullRecrop)
        #expect(!PageSource.importedPDF.canChangeColorMode)
    }
}
