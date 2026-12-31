import Foundation

public enum FileNameHelper {
    /// Generates the default scan name: `Scan 2026-12-23 10.30`.
    public static func defaultScanName(for date: Date = Date(), calendar: Calendar = .current) -> String {
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let year = components.year ?? 2026
        let month = components.month ?? 1
        let day = components.day ?? 1
        let hour = components.hour ?? 0
        let minute = components.minute ?? 0
        return String(format: "Scan %04d-%02d-%02d %02d.%02d", year, month, day, hour, minute)
    }

    /// Validates a document or folder name. Returns an error message string when invalid, or `nil` when valid.
    public static func validate(
        _ rawName: String,
        existingNames: [String] = [],
        kind: String = "document"
    ) -> String? {
        let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty {
            return "Name can't be empty."
        }
        if name.contains("/") || name.contains(":") {
            return "Names can't contain / or :"
        }
        if existingNames.contains(where: { $0.compare(name, options: .caseInsensitive) == .orderedSame }) {
            return "A \(kind) with this name already exists."
        }
        return nil
    }

    /// Returns a unique name by appending ` 2`, ` 3`, ... if needed.
    public static func uniqueName(base: String, existingNames: [String]) -> String {
        let lowered = Set(existingNames.map { $0.lowercased() })
        if !lowered.contains(base.lowercased()) {
            return base
        }
        var counter = 2
        while lowered.contains("\(base) \(counter)".lowercased()) {
            counter += 1
        }
        return "\(base) \(counter)"
    }
}
