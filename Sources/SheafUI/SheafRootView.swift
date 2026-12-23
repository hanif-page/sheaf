#if os(iOS)
import SwiftUI
import SheafCore

/// Root container view placeholder replaced incrementally across Stages 3–7.
@MainActor
public struct SheafRootView: View {
    public init() {}

    public var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Image(systemName: "doc.viewfinder")
                    .font(.system(size: 56))
                    .foregroundStyle(.secondary)
                Text(SheafCoreInfo.appName)
                    .font(.largeTitle.bold())
                Text("iOS 26 native setup ready.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(24)
        }
    }
}
#endif
