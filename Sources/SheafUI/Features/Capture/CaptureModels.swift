#if os(iOS)
import UIKit
import CoreGraphics
import SheafCore

/// Normalized quadrilateral corners in image space (`(0,0)` top-left, `(1,1)` bottom-right).
public struct NormalizedQuad: Equatable, Sendable {
    public var topLeft: CGPoint
    public var topRight: CGPoint
    public var bottomRight: CGPoint
    public var bottomLeft: CGPoint

    public init(
        topLeft: CGPoint,
        topRight: CGPoint,
        bottomRight: CGPoint,
        bottomLeft: CGPoint
    ) {
        self.topLeft = topLeft
        self.topRight = topRight
        self.bottomRight = bottomRight
        self.bottomLeft = bottomLeft
    }

    public static let fullImage = NormalizedQuad(
        topLeft: CGPoint(x: 0, y: 0),
        topRight: CGPoint(x: 1, y: 0),
        bottomRight: CGPoint(x: 1, y: 1),
        bottomLeft: CGPoint(x: 0, y: 1)
    )

    public var isFullImage: Bool {
        self == .fullImage
    }
}

/// In-memory page being reviewed or edited before writing to a PDF.
public struct CapturedPage: Identifiable, @unchecked Sendable {
    public let id: UUID
    public var source: PageSource
    public var originalImage: UIImage
    public var croppedImage: UIImage
    public var quad: NormalizedQuad
    public var rotationDegrees: Int
    public var colorMode: ColorMode

    public init(
        id: UUID = UUID(),
        source: PageSource,
        originalImage: UIImage,
        croppedImage: UIImage? = nil,
        quad: NormalizedQuad = .fullImage,
        rotationDegrees: Int = 0,
        colorMode: ColorMode = .color
    ) {
        self.id = id
        self.source = source
        self.originalImage = originalImage
        self.croppedImage = croppedImage ?? originalImage
        self.quad = quad
        self.rotationDegrees = ((rotationDegrees % 360) + 360) % 360
        self.colorMode = colorMode
    }

    public func toPageItem() -> PageItem {
        PageItem(id: id, source: source, rotationDegrees: rotationDegrees, colorMode: colorMode)
    }
}

public enum CaptureSource: String, Identifiable, Sendable {
    case camera
    case photos
    case importPDF

    public var id: String { rawValue }
}
#endif
