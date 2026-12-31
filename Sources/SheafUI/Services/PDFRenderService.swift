#if os(iOS)
import UIKit
import PDFKit
import SheafCore

/// Native PDF rendering, thumbnail extraction, split, and merge service built on
/// `UIGraphicsPDFRenderer` and `PDFKit`.
public enum PDFRenderService {
    /// Renders captured pages into a single PDF using the configured page size,
    /// quality (Regular ≈150 DPI / High ≈300 DPI), rotation, and color mode.
    public static func renderPDF(pages: [CapturedPage], settings: ScanSettings) -> Data {
        let output = NSMutableData()
        let defaultBounds = CGRect(x: 0, y: 0, width: 595, height: 842)
        let format = UIGraphicsPDFRendererFormat()
        let renderer = UIGraphicsPDFRenderer(bounds: defaultBounds, format: format)

        let data = renderer.pdfData { ctx in
            for page in pages {
                let colored = ImageProcessingService.applyColorMode(page.colorMode, to: page.croppedImage)
                let oriented = ImageProcessingService.rotate(colored, degrees: page.rotationDegrees)
                let compressed = downsampleAndCompress(oriented, quality: settings.quality)

                let imgSize = PageDimensions(
                    widthPoints: Double(max(1, compressed.size.width)),
                    heightPoints: Double(max(1, compressed.size.height))
                )
                let pageDims = settings.pageSize.pointDimensions ?? imgSize
                let pageRect = CGRect(x: 0, y: 0, width: pageDims.widthPoints, height: pageDims.heightPoints)
                ctx.beginPage(withBounds: pageRect, pageInfo: [:])

                let fitted = settings.pageSize.fitRect(for: imgSize, marginPoints: 18)
                compressed.draw(in: CGRect(x: fitted.x, y: fitted.y, width: fitted.width, height: fitted.height))
            }
        }
        output.append(data)
        return output as Data
    }

    public static func pageCount(of url: URL) -> Int {
        PDFDocument(url: url)?.pageCount ?? 0
    }

    public static func thumbnail(of url: URL, pageIndex: Int = 0, maxSize: CGSize = CGSize(width: 240, height: 340)) -> UIImage? {
        guard let doc = PDFDocument(url: url),
              let page = doc.page(at: pageIndex) else {
            return nil
        }
        return page.thumbnail(of: maxSize, for: .mediaBox)
    }

    public static func extractPages(from sourceURL: URL, pageIndices: [Int]) -> Data? {
        guard let source = PDFDocument(url: sourceURL) else { return nil }
        let out = PDFDocument()
        for idx in pageIndices {
            guard let page = source.page(at: idx) else { continue }
            out.insert(page, at: out.pageCount)
        }
        return out.pageCount > 0 ? out.dataRepresentation() : nil
    }

    public static func mergePDFs(urls: [URL]) -> Data? {
        let out = PDFDocument()
        for url in urls {
            guard let source = PDFDocument(url: url) else { continue }
            for idx in 0..<source.pageCount {
                guard let page = source.page(at: idx) else { continue }
                out.insert(page, at: out.pageCount)
            }
        }
        return out.pageCount > 0 ? out.dataRepresentation() : nil
    }

    public static func rewritePDF(at url: URL, reorderedIndices: [Int], rotations: [Int: Int] = [:]) -> Data? {
        guard let source = PDFDocument(url: url) else { return nil }
        let out = PDFDocument()
        for (newIdx, srcIdx) in reorderedIndices.enumerated() {
            guard let page = source.page(at: srcIdx) else { continue }
            if let extraRot = rotations[srcIdx], extraRot != 0 {
                page.rotation = (page.rotation + extraRot) % 360
            }
            out.insert(page, at: newIdx)
        }
        return out.pageCount > 0 ? out.dataRepresentation() : nil
    }

    private static func downsampleAndCompress(_ image: UIImage, quality: ScanQuality) -> UIImage {
        let maxDimension: CGFloat = quality == .high ? 3508 : 1754
        let longest = max(image.size.width, image.size.height)
        let scaled: UIImage
        if longest > maxDimension, longest > 0 {
            let ratio = maxDimension / longest
            let newSize = CGSize(width: image.size.width * ratio, height: image.size.height * ratio)
            scaled = UIGraphicsImageRenderer(size: newSize).image { _ in
                image.draw(in: CGRect(origin: .zero, size: newSize))
            }
        } else {
            scaled = image
        }
        guard let jpeg = scaled.jpegData(compressionQuality: quality.jpegQuality),
              let redecoded = UIImage(data: jpeg) else {
            return scaled
        }
        return redecoded
    }
}
#endif
