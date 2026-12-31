#if os(iOS)
import Foundation
import SwiftUI
import SheafUI

@main
struct SheafApp: App {
    private let isUITesting = ProcessInfo.processInfo.arguments.contains("--uitesting")

    var body: some Scene {
        WindowGroup {
            SheafRootView(isUITesting: isUITesting)
        }
    }
}
#endif
