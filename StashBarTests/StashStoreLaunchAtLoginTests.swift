import Foundation
import Testing
@testable import StashBar

@MainActor
struct StashStoreLaunchAtLoginTests {
    @Test func reflectsInitialLaunchAtLoginState() {
        let controller = MockLaunchAtLoginController(isEnabled: true)
        let repository = StashRepository(baseDirectoryURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true))

        let store = StashStore(repository: repository, launchAtLoginController: controller)

        #expect(store.launchAtLoginEnabled == true)
    }

    @Test func togglesLaunchAtLoginThroughController() throws {
        let controller = MockLaunchAtLoginController(isEnabled: false)
        let repository = StashRepository(baseDirectoryURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true))
        let store = StashStore(repository: repository, launchAtLoginController: controller)

        try store.setLaunchAtLoginEnabled(true)

        #expect(store.launchAtLoginEnabled == true)
        #expect(controller.isEnabled == true)
        #expect(controller.lastRequestedValue == true)
    }
}

private final class MockLaunchAtLoginController: LaunchAtLoginControlling {
    var isEnabled: Bool
    var lastRequestedValue: Bool?

    init(isEnabled: Bool) {
        self.isEnabled = isEnabled
    }

    func setEnabled(_ enabled: Bool) throws {
        lastRequestedValue = enabled
        isEnabled = enabled
    }
}
