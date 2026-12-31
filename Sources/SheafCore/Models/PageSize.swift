import Foundation

public enum MeasurementUnit: String, Codable, Hashable, Sendable {
    case millimeters = "mm"
    case inches = "in"

    public func toPoints(_ value: Double) -> Double {
        switch self {
        case .millimeters: value * 72.0 / 25.4
        case .inches: value * 72.0
        }
    }

    public func toMillimeters(_ value: Double) -> Double {
        switch self {
        case .millimeters: value
        case .inches: value * 25.4
        }
    }
}

public struct PageDimensions: Equatable, Hashable, Sendable, Codable {
    public let widthPoints: Double
    public let heightPoints: Double

    public init(widthPoints: Double, heightPoints: Double) {
        self.widthPoints = widthPoints
        self.heightPoints = heightPoints
    }
}

public struct ImageRect: Equatable, Sendable {
    public let x: Double
    public let y: Double
    public let width: Double
    public let height: Double

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }
}

public enum PageSize: Codable, Hashable, Sendable {
    case a4
    case letter
    case legal
    case a5
    case a3
    case original
    case custom(width: Double, height: Double, unit: MeasurementUnit)

    public static let minCustomMM: Double = 50
    public static let maxCustomMM: Double = 600

    public var displayName: String {
        switch self {
        case .a4: "A4"
        case .letter: "US Letter"
        case .legal: "US Legal"
        case .a5: "A5"
        case .a3: "A3"
        case .original: "Original"
        case .custom(let width, let height, let unit):
            "Custom \(Self.formatNumber(width)) × \(Self.formatNumber(height)) \(unit.rawValue)"
        }
    }

    /// Standard page size in PDF points (72 pt = 1 in). Returns `nil` for `.original`.
    public var pointDimensions: PageDimensions? {
        switch self {
        case .a4: PageDimensions(widthPoints: 595, heightPoints: 842)
        case .letter: PageDimensions(widthPoints: 612, heightPoints: 792)
        case .legal: PageDimensions(widthPoints: 612, heightPoints: 1008)
        case .a5: PageDimensions(widthPoints: 420, heightPoints: 595)
        case .a3: PageDimensions(widthPoints: 842, heightPoints: 1191)
        case .original: nil
        case .custom(let width, let height, let unit):
            PageDimensions(
                widthPoints: unit.toPoints(width),
                heightPoints: unit.toPoints(height)
            )
        }
    }

    /// Validates a custom dimension value against the 50–600 mm range.
    public static func validateCustom(width: Double, height: Double, unit: MeasurementUnit) -> String? {
        let widthMM = unit.toMillimeters(width)
        let heightMM = unit.toMillimeters(height)
        if !widthMM.isFinite || widthMM < minCustomMM || widthMM > maxCustomMM {
            return "Width must be between 50 and 600 mm"
        }
        if !heightMM.isFinite || heightMM < minCustomMM || heightMM > maxCustomMM {
            return "Height must be between 50 and 600 mm"
        }
        return nil
    }

    /// Computes a centered, aspect-preserving rect fitting `imageSize` inside this page with margins.
    public func fitRect(for imageSize: PageDimensions, marginPoints: Double = 18) -> ImageRect {
        guard imageSize.widthPoints > 0, imageSize.heightPoints > 0 else {
            return ImageRect(x: 0, y: 0, width: 0, height: 0)
        }
        guard let page = pointDimensions else {
            return ImageRect(x: 0, y: 0, width: imageSize.widthPoints, height: imageSize.heightPoints)
        }

        let safeWidth = max(1, page.widthPoints - marginPoints * 2)
        let safeHeight = max(1, page.heightPoints - marginPoints * 2)
        let scale = min(safeWidth / imageSize.widthPoints, safeHeight / imageSize.heightPoints)
        let fittedWidth = imageSize.widthPoints * scale
        let fittedHeight = imageSize.heightPoints * scale

        return ImageRect(
            x: (page.widthPoints - fittedWidth) / 2,
            y: (page.heightPoints - fittedHeight) / 2,
            width: fittedWidth,
            height: fittedHeight
        )
    }

    private static func formatNumber(_ value: Double) -> String {
        value.rounded() == value ? String(Int(value)) : String(format: "%.1f", value)
    }
}
