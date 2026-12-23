import Testing
@testable import SheafCore

@Suite("SheafCore Smoke Tests")
struct SheafCoreSmokeTests {
    @Test("App metadata matches specification")
    func metadataMatchesSpec() {
        #expect(SheafCoreInfo.appName == "Sheaf")
        #expect(SheafCoreInfo.bundleIdentifier == "io.github.hanif-page.sheaf")
        #expect(SheafCoreInfo.version == "1.0")
    }
}
