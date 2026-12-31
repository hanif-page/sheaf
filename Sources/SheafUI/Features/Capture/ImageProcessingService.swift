#if os(iOS)
import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins
import Vision
import SheafCore

/// Vision document edge detection and CoreImage perspective/color pipeline.
public enum ImageProcessingService {
    private static let context = CIContext()

    /// Detects document corners on a photo using Vision. Returns `nil` if no confident quad is found.
    public static func detectDocumentQuad(in image: UIImage) -> NormalizedQuad? {
        guard let cgImage = image.cgImage else { return nil }
        let request = VNDetectDocumentSegmentationRequest()
        let handler = VNImageRequestHandler(cgImage: cgImage, orientation: cgOrientation(for: image.imageOrientation))
        do {
            try handler.perform([request])
            guard let observation = request.results?.first else { return nil }
            // Convert Vision's bottom-left origin to UIKit's top-left origin.
            return NormalizedQuad(
                topLeft: CGPoint(x: observation.topLeft.x, y: 1 - observation.topLeft.y),
                topRight: CGPoint(x: observation.topRight.x, y: 1 - observation.topRight.y),
                bottomRight: CGPoint(x: observation.bottomRight.x, y: 1 - observation.bottomRight.y),
                bottomLeft: CGPoint(x: observation.bottomLeft.x, y: 1 - observation.bottomLeft.y)
            )
        } catch {
            return nil
        }
    }

    /// Applies perspective correction for `quad` (when not full image).
    public static func perspectiveCorrect(_ image: UIImage, quad: NormalizedQuad) -> UIImage {
        guard !quad.isFullImage, let ciImage = CIImage(image: image)?.oriented(cgOrientation(for: image.imageOrientation)) else {
            return image
        }
        let extent = ciImage.extent
        let filter = CIFilter.perspectiveCorrection()
        filter.inputImage = ciImage
        filter.topLeft = CGPoint(x: quad.topLeft.x * extent.width, y: (1 - quad.topLeft.y) * extent.height)
        filter.topRight = CGPoint(x: quad.topRight.x * extent.width, y: (1 - quad.topRight.y) * extent.height)
        filter.bottomRight = CGPoint(x: quad.bottomRight.x * extent.width, y: (1 - quad.bottomRight.y) * extent.height)
        filter.bottomLeft = CGPoint(x: quad.bottomLeft.x * extent.width, y: (1 - quad.bottomLeft.y) * extent.height)

        guard let output = filter.outputImage,
              let cg = context.createCGImage(output, from: output.extent) else {
            return image
        }
        return UIImage(cgImage: cg)
    }

    /// Applies Sheaf color mode (`Color`, `Grayscale`, `Black & White`, `Auto-enhance`).
    public static func applyColorMode(_ mode: ColorMode, to image: UIImage) -> UIImage {
        guard mode != .color, let input = CIImage(image: image)?.oriented(cgOrientation(for: image.imageOrientation)) else {
            return image
        }

        let output: CIImage?
        switch mode {
        case .color:
            output = input
        case .grayscale:
            let filter = CIFilter.colorControls()
            filter.inputImage = input
            filter.saturation = 0
            filter.contrast = 1.15
            output = filter.outputImage
        case .blackAndWhite:
            let mono = CIFilter.colorControls()
            mono.inputImage = input
            mono.saturation = 0
            mono.contrast = 2.0
            mono.brightness = 0.08
            let threshold = CIFilter.exposureAdjust()
            threshold.inputImage = mono.outputImage
            threshold.ev = 0.35
            output = threshold.outputImage
        case .autoEnhance:
            let controls = CIFilter.colorControls()
            controls.inputImage = input
            controls.contrast = 1.2
            controls.brightness = 0.06
            controls.saturation = 1.05
            output = controls.outputImage
        }

        guard let output, let cg = context.createCGImage(output, from: output.extent) else {
            return image
        }
        return UIImage(cgImage: cg)
    }

    /// Rotates a `UIImage` clockwise by 90-degree increments.
    public static func rotate(_ image: UIImage, degrees: Int) -> UIImage {
        let normalized = ((degrees % 360) + 360) % 360
        guard normalized != 0 else { return image }

        let radians = CGFloat(normalized) * .pi / 180
        let swapSize = normalized == 90 || normalized == 270
        let targetSize = swapSize
            ? CGSize(width: image.size.height, height: image.size.width)
            : image.size

        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { ctx in
            ctx.cgContext.translateBy(x: targetSize.width / 2, y: targetSize.height / 2)
            ctx.cgContext.rotate(by: radians)
            image.draw(in: CGRect(
                x: -image.size.width / 2,
                y: -image.size.height / 2,
                width: image.size.width,
                height: image.size.height
            ))
        }
    }

    private static func cgOrientation(for orientation: UIImage.Orientation) -> CGImagePropertyOrientation {
        switch orientation {
        case .up: .up
        case .down: .down
        case .left: .left
        case .right: .right
        case .upMirrored: .upMirrored
        case .downMirrored: .downMirrored
        case .leftMirrored: .leftMirrored
        case .rightMirrored: .rightMirrored
        @unknown default: .up
        }
    }
}
#endif
