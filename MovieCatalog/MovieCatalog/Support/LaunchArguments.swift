//
//  LaunchArguments.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 17/10/26.
//

import Foundation

/// Launch arguments the app understands. UI tests pass them through `XCUIApplication.launchArguments`.
nonisolated enum LaunchArguments {
    /// Keeps the diary in memory (so every run starts empty) and, in debug builds, answers network requests
    /// with built-in fixtures instead of calling TMDb.
    static let uiTesting = "UI_TESTING"

    /// With ``uiTesting``, makes every network request fail, to exercise the error state.
    static let simulateNetworkFailure = "UI_TESTING_NETWORK_FAILURE"

    /// Whether the app was launched by a UI test.
    static var isUITesting: Bool {
        ProcessInfo.processInfo.arguments.contains(uiTesting)
    }

    /// Whether the fixtures should answer every request with a server error.
    static var isSimulatingNetworkFailure: Bool {
        ProcessInfo.processInfo.arguments.contains(simulateNetworkFailure)
    }
}
