#if os(iOS)
import SwiftUI
import SheafCore

/// Inset-grouped Settings screen (`14.1`–`14.12`).
@MainActor
public struct SettingsView: View {
    @Bindable public var store: SheafLibraryStore
    @Binding public var defaultSettings: ScanSettings

    @AppStorage("sheaf.drive.enabled") private var driveEnabled = false
    @AppStorage("sheaf.drive.folderName") private var driveFolderName = "Sheaf Scans"
    @AppStorage("sheaf.drive.useCellular") private var driveUseCellular = true

    @State private var showCustomSize = false
    @State private var customWidthText = "210"
    @State private var customHeightText = "297"
    @State private var customUnit: MeasurementUnit = .millimeters
    @State private var customError: String?

    public init(store: SheafLibraryStore, defaultSettings: Binding<ScanSettings>) {
        self.store = store
        self._defaultSettings = defaultSettings
    }

    private var driveConfigured: Bool {
        guard let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
              let dict = NSDictionary(contentsOf: url) as? [String: Any],
              let clientID = dict["GIDClientID"] as? String else {
            return false
        }
        return !clientID.isEmpty && !clientID.contains("REPLACE_WITH")
    }

    private var totalSpaceText: String {
        let bytes = (try? store.documentStore.totalByteSize()) ?? 0
        return store.formatBytes(bytes)
    }

    public var body: some View {
        Form {
            Section("Scanning") {
                NavigationLink {
                    pageSizePicker
                } label: {
                    LabeledContent("Default Page Size", value: defaultSettings.pageSize.displayName)
                }

                NavigationLink {
                    qualityPicker
                } label: {
                    LabeledContent("Default Quality", value: defaultSettings.quality.displayName)
                }

                NavigationLink {
                    colorModePicker
                } label: {
                    LabeledContent("Default Color Mode", value: defaultSettings.colorMode.displayName)
                }
            }

            Section {
                LabeledContent("New Document Name", value: "Scan + date & time")
            } header: {
                Text("Naming")
            } footer: {
                Text("Preview: \(FileNameHelper.defaultScanName())")
            }

            Section {
                Toggle("Sync to Google Drive", isOn: $driveEnabled)
                    .tint(SheafColors.accent)

                if driveEnabled {
                    if !driveConfigured {
                        HStack(spacing: SheafSpacing.xs) {
                            Image(systemName: SheafSymbols.cloudOffline)
                                .foregroundStyle(SheafColors.statusWarning)
                            Text("Add Config/Secrets.plist with your GCP iOS OAuth Client ID to connect Drive.")
                                .font(SheafTypography.footnote)
                                .foregroundStyle(SheafColors.labelSecondary)
                        }
                    } else {
                        TextField("Drive Folder", text: $driveFolderName)
                        Toggle("Use Cellular Data", isOn: $driveUseCellular)
                            .tint(SheafColors.accent)
                        Button("Sync Now") {
                            store.showToast("Drive sync queued", tone: .info)
                        }
                        .foregroundStyle(SheafColors.accent)
                    }
                }
            } header: {
                Text("Google Drive")
            } footer: {
                Text("Mirror your Sheaf folder to Google Drive. Deleting on iPhone never deletes on Drive.")
            }

            Section("Storage") {
                LabeledContent("Files Location", value: "On My iPhone › Sheaf")
                NavigationLink {
                    RecentlyDeletedView(store: store)
                } label: {
                    LabeledContent("Recently Deleted", value: "\(store.trashItems.count)")
                }
                LabeledContent("Space Used", value: totalSpaceText)
            }

            Section("About") {
                LabeledContent("Version", value: "\(SheafCoreInfo.version) (1)")
                if let url = URL(string: "https://github.com/hanif-page/sheaf") {
                    Link("Source Code on GitHub", destination: url)
                        .foregroundStyle(SheafColors.accent)
                }
                NavigationLink("Open-Source Licenses") {
                    licensesView
                }
                .accessibilityIdentifier("sheaf.settings.licenses")
                LabeledContent("License", value: "MIT")
            }
        }
        .navigationTitle("Settings")
        .tint(SheafColors.accent)
    }

    private var pageSizePicker: some View {
        let presets: [(String, PageSize)] = [
            ("A4 (210 × 297 mm)", .a4),
            ("US Letter (8.5 × 11 in)", .letter),
            ("US Legal (8.5 × 14 in)", .legal),
            ("A5 (148 × 210 mm)", .a5),
            ("A3 (297 × 420 mm)", .a3),
            ("Original (matches scan)", .original),
        ]

        return Form {
            Section {
                ForEach(presets, id: \.0) { label, size in
                    Button {
                        showCustomSize = false
                        defaultSettings.pageSize = size
                    } label: {
                        HStack {
                            Text(label)
                                .foregroundStyle(SheafColors.labelPrimary)
                            Spacer()
                            if !showCustomSize && defaultSettings.pageSize == size {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(SheafColors.accent)
                            }
                        }
                    }
                }

                Button {
                    showCustomSize = true
                } label: {
                    HStack {
                        Text("Custom…")
                            .foregroundStyle(SheafColors.labelPrimary)
                        Spacer()
                        if showCustomSize {
                            Image(systemName: "checkmark")
                                .foregroundStyle(SheafColors.accent)
                        }
                    }
                }
            }

            if showCustomSize {
                Section("Custom Dimensions") {
                    Picker("Unit", selection: $customUnit) {
                        Text("mm").tag(MeasurementUnit.millimeters)
                        Text("in").tag(MeasurementUnit.inches)
                    }
                    .pickerStyle(.segmented)
                    TextField("Width", text: $customWidthText)
                        .keyboardType(.decimalPad)
                    TextField("Height", text: $customHeightText)
                        .keyboardType(.decimalPad)
                    if let customError {
                        Text(customError)
                            .font(SheafTypography.footnote)
                            .foregroundStyle(SheafColors.statusDanger)
                    }
                    Button("Apply Custom Size") {
                        applyCustomSize()
                    }
                    .foregroundStyle(SheafColors.accent)
                }
            }
        }
        .navigationTitle("Page Size")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var qualityPicker: some View {
        Form {
            ForEach(ScanQuality.allCases, id: \.self) { quality in
                Button {
                    defaultSettings.quality = quality
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(quality.displayName)
                                .foregroundStyle(SheafColors.labelPrimary)
                            Text(
                                quality == .regular
                                    ? "≈150 DPI · about 150–300 KB per page"
                                    : "≈300 DPI · about 0.6–1.2 MB per page"
                            )
                            .font(SheafTypography.footnote)
                            .foregroundStyle(SheafColors.labelSecondary)
                        }
                        Spacer()
                        if defaultSettings.quality == quality {
                            Image(systemName: "checkmark")
                                .foregroundStyle(SheafColors.accent)
                        }
                    }
                }
            }
        }
        .navigationTitle("Scan Quality")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var colorModePicker: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: SheafSpacing.lg) {
                ForEach(ColorMode.allCases, id: \.self) { mode in
                    ColorModeCard(mode: mode, isSelected: defaultSettings.colorMode == mode) {
                        defaultSettings.colorMode = mode
                    }
                }
            }
            .padding(SheafSpacing.lg)
        }
        .background(SheafColors.bgSecondary.ignoresSafeArea())
        .navigationTitle("Color Mode")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var licensesView: some View {
        List {
            ForEach([
                ("GoogleSignIn-iOS", "Apache 2.0"),
                ("AppAuth-iOS", "Apache 2.0"),
                ("GTMAppAuth", "Apache 2.0"),
                ("GTMSessionFetcher", "Apache 2.0"),
            ], id: \.0) { name, license in
                LabeledContent(name, value: license)
            }
        }
        .navigationTitle("Open-Source Licenses")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func applyCustomSize() {
        guard let width = Double(customWidthText.replacingOccurrences(of: ",", with: ".")),
              let height = Double(customHeightText.replacingOccurrences(of: ",", with: ".")) else {
            customError = "Enter numeric width and height."
            return
        }
        if let err = PageSize.validateCustom(width: width, height: height, unit: customUnit) {
            customError = err
        } else {
            customError = nil
            defaultSettings.pageSize = .custom(width: width, height: height, unit: customUnit)
        }
    }
}
#endif
