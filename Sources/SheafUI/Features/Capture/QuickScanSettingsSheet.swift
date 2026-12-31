#if os(iOS)
import SwiftUI
import SheafCore

/// Pre-scan quick settings sheet (`04.2`, `04.3`, `04.4`).
@MainActor
public struct QuickScanSettingsSheet: View {
    public let source: CaptureSource
    @Binding public var settings: ScanSettings
    public let onMakeDefaults: (ScanSettings) -> Void
    public let onContinue: (ScanSettings) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var useCustomSize = false
    @State private var customWidthText = "210"
    @State private var customHeightText = "297"
    @State private var customUnit: MeasurementUnit = .millimeters
    @State private var validationError: String?

    public init(
        source: CaptureSource,
        settings: Binding<ScanSettings>,
        onMakeDefaults: @escaping (ScanSettings) -> Void,
        onContinue: @escaping (ScanSettings) -> Void
    ) {
        self.source = source
        self._settings = settings
        self.onMakeDefaults = onMakeDefaults
        self.onContinue = onContinue
    }

    private let standardPresets: [(String, PageSize)] = [
        ("A4", .a4),
        ("Letter", .letter),
        ("Legal", .legal),
        ("A5", .a5),
        ("A3", .a3),
        ("Original", .original),
    ]

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SheafSpacing.lg) {
                    Text("For this scan only")
                        .font(SheafTypography.footnote)
                        .foregroundStyle(SheafColors.labelSecondary)

                    VStack(alignment: .leading, spacing: SheafSpacing.xs) {
                        Text("Page Size")
                            .font(SheafTypography.headline)
                            .foregroundStyle(SheafColors.labelPrimary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: SheafSpacing.xs) {
                                ForEach(standardPresets, id: \.0) { label, size in
                                    SheafChip(label, isSelected: !useCustomSize && settings.pageSize == size) {
                                        useCustomSize = false
                                        validationError = nil
                                        settings.pageSize = size
                                    }
                                }
                                SheafChip("Custom…", isSelected: useCustomSize) {
                                    useCustomSize = true
                                    validateCustomSize()
                                }
                            }
                        }

                        if useCustomSize {
                            VStack(alignment: .leading, spacing: SheafSpacing.xs) {
                                HStack(spacing: SheafSpacing.sm) {
                                    labeledNumberField("Width", text: $customWidthText)
                                    labeledNumberField("Height", text: $customHeightText)
                                    Picker("Unit", selection: $customUnit) {
                                        Text("mm").tag(MeasurementUnit.millimeters)
                                        Text("in").tag(MeasurementUnit.inches)
                                    }
                                    .pickerStyle(.segmented)
                                    .frame(width: 96)
                                }
                                if let validationError {
                                    Text(validationError)
                                        .font(SheafTypography.footnote)
                                        .foregroundStyle(SheafColors.statusDanger)
                                }
                            }
                            .padding(.top, SheafSpacing.xs)
                            .onChange(of: customWidthText) { _, _ in validateCustomSize() }
                            .onChange(of: customHeightText) { _, _ in validateCustomSize() }
                            .onChange(of: customUnit) { _, _ in validateCustomSize() }
                        }
                    }

                    VStack(alignment: .leading, spacing: SheafSpacing.xs) {
                        Text("Quality")
                            .font(SheafTypography.headline)
                            .foregroundStyle(SheafColors.labelPrimary)

                        Picker("Quality", selection: $settings.quality) {
                            ForEach(ScanQuality.allCases, id: \.self) { quality in
                                Text(quality.displayName).tag(quality)
                            }
                        }
                        .pickerStyle(.segmented)

                        Text(
                            settings.quality == .regular
                                ? "≈150 DPI · smaller files"
                                : "≈300 DPI · best for printing"
                        )
                        .font(SheafTypography.footnote)
                        .foregroundStyle(SheafColors.labelSecondary)
                    }

                    VStack(spacing: SheafSpacing.xs) {
                        PrimaryButton(
                            title: source == .camera ? "Start Scanning" : "Choose Photos",
                            isDisabled: useCustomSize && validationError != nil
                        ) {
                            onContinue(settings)
                            dismiss()
                        }
                        .accessibilityIdentifier("sheaf.quickSettings.continue")

                        Button("Make these my defaults") {
                            onMakeDefaults(settings)
                        }
                        .font(SheafTypography.footnote)
                        .foregroundStyle(SheafColors.accent)
                        .padding(.top, SheafSpacing.xxs)
                    }
                    .padding(.top, SheafSpacing.xs)
                }
                .padding(SheafSpacing.md)
            }
            .background(SheafColors.bgSecondary.ignoresSafeArea())
            .navigationTitle("Scan Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationCornerRadius(SheafRadius.sheet)
        .onAppear {
            if case .custom(let w, let h, let unit) = settings.pageSize {
                useCustomSize = true
                customWidthText = String(format: w.rounded() == w ? "%.0f" : "%.1f", w)
                customHeightText = String(format: h.rounded() == h ? "%.0f" : "%.1f", h)
                customUnit = unit
            }
        }
    }

    private func labeledNumberField(_ title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(SheafTypography.caption2)
                .foregroundStyle(SheafColors.labelSecondary)
            TextField(title, text: text)
                .keyboardType(.decimalPad)
                .padding(.horizontal, SheafSpacing.xs)
                .frame(height: 36)
                .background(SheafColors.bgTertiary, in: RoundedRectangle(cornerRadius: SheafRadius.sm, style: .continuous))
        }
    }

    private func validateCustomSize() {
        guard let width = Double(customWidthText.replacingOccurrences(of: ",", with: ".")),
              let height = Double(customHeightText.replacingOccurrences(of: ",", with: ".")) else {
            validationError = "Enter numeric width and height."
            return
        }
        if let err = PageSize.validateCustom(width: width, height: height, unit: customUnit) {
            validationError = err
        } else {
            validationError = nil
            settings.pageSize = .custom(width: width, height: height, unit: customUnit)
        }
    }
}
#endif
