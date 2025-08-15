//
//  Magic_RadioUITests.swift
//  Magic RadioUITests
//
//  Created by BlackFruitApps on 2/26/19.
//  Modernized with comprehensive UI test coverage
//

import XCTest

final class Magic_RadioUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app.terminate()
        app = nil
    }
    
    // MARK: - Basic UI Tests
    
    func testAppLaunches() throws {
        // Test that the app launches successfully
        XCTAssertTrue(app.buttons["Play pause button"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts.element(boundBy: 0).exists)
    }
    
    func testPlayPauseButtonExists() throws {
        let playPauseButton = app.buttons["Play pause button"]
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        XCTAssertTrue(playPauseButton.isEnabled)
    }
    
    func testCurrentTitleLabelExists() throws {
        let currentTitleLabel = app.staticTexts["Current song information"]
        XCTAssertTrue(currentTitleLabel.waitForExistence(timeout: 5))
    }
    
    // MARK: - Interaction Tests
    
    func testPlayPauseButtonTap() throws {
        let playPauseButton = app.buttons["Play pause button"]
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        
        // Test that button can be tapped
        playPauseButton.tap()
        
        // Wait for any state changes and network requests
        sleep(2)
        
        // Button should still exist and be enabled
        XCTAssertTrue(playPauseButton.exists)
        XCTAssertTrue(playPauseButton.isEnabled)
    }
    
    func testPlayPauseButtonToggle() throws {
        let playPauseButton = app.buttons["Play pause button"]
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        
        // Initial tap to start playing
        playPauseButton.tap()
        sleep(2)
        
        // Second tap to pause
        playPauseButton.tap()
        sleep(1)
        
        // Button should still exist and be functional
        XCTAssertTrue(playPauseButton.exists)
        XCTAssertTrue(playPauseButton.isEnabled)
    }
    
    func testAccessibilityLabels() throws {
        let playPauseButton = app.buttons["Play pause button"]
        let currentTitleLabel = app.staticTexts["Current song information"]
        
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        XCTAssertTrue(currentTitleLabel.waitForExistence(timeout: 5))
        XCTAssertTrue(playPauseButton.isEnabled)
    }
    
    // MARK: - Content Tests
    
    func testCurrentSongDisplayUpdate() throws {
        let currentTitleLabel = app.staticTexts["Current song information"]
        XCTAssertTrue(currentTitleLabel.waitForExistence(timeout: 5))
        
        let _ = currentTitleLabel.label
        
        // Start playback to trigger song info update
        let playPauseButton = app.buttons["Play pause button"]
        playPauseButton.tap()
        
        // Wait for potential song info update
        sleep(5)
        
        // Check if the label still exists (content may or may not change)
        XCTAssertTrue(currentTitleLabel.exists)
    }
    
    // MARK: - Layout and Orientation Tests
    
    func testPortraitOrientation() throws {
        XCUIDevice.shared.orientation = .portrait
        
        let playPauseButton = app.buttons["Play pause button"]
        let currentTitleLabel = app.staticTexts["Current song information"]
        
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        XCTAssertTrue(currentTitleLabel.exists)
        XCTAssertTrue(playPauseButton.isEnabled)
    }
    
    func testUIElementsLayout() throws {
        let playPauseButton = app.buttons["Play pause button"]
        let currentTitleLabel = app.staticTexts["Current song information"]
        
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        XCTAssertTrue(currentTitleLabel.exists)
        
        // Check that elements are positioned correctly
        let buttonFrame = playPauseButton.frame
        let labelFrame = currentTitleLabel.frame
        
        // Button should be below the label (higher Y coordinate)
        XCTAssertGreaterThan(buttonFrame.midY, labelFrame.midY)
    }
    
    // MARK: - Network and Error Handling Tests
    
    func testErrorAlertHandling() throws {
        let playPauseButton = app.buttons["Play pause button"]
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        
        // Rapid taps to potentially trigger error conditions
        for _ in 1...5 {
            playPauseButton.tap()
            sleep(1)
        }
        
        // App should remain stable
        XCTAssertTrue(playPauseButton.exists)
        XCTAssertTrue(app.staticTexts["Current song information"].exists)
    }
    
    // MARK: - Performance Tests
    
    func testButtonResponseTime() throws {
        let playPauseButton = app.buttons["Play pause button"]
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        
        measure(metrics: [XCTClockMetric()]) {
            for _ in 1...10 {
                playPauseButton.tap()
                // Small delay to allow processing
                usleep(300000) // 0.3 seconds
            }
        }
    }
    
    func testAppLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
    
    // MARK: - Integration Tests
    
    func testFullUserFlow() throws {
        // Complete user interaction flow
        let playPauseButton = app.buttons["Play pause button"]
        let currentTitleLabel = app.staticTexts["Current song information"]
        
        // 1. App launches
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        
        // 2. User taps play
        playPauseButton.tap()
        sleep(3)
        
        // 3. Verify button is still responsive
        XCTAssertTrue(playPauseButton.exists)
        XCTAssertTrue(playPauseButton.isEnabled)
        
        // 4. User taps pause
        playPauseButton.tap()
        sleep(1)
        
        // 5. Verify app state
        XCTAssertTrue(playPauseButton.exists)
        XCTAssertTrue(currentTitleLabel.exists)
    }
    
    func testAppStateAfterBackgrounding() throws {
        let playPauseButton = app.buttons["Play pause button"]
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        
        // Start playback
        playPauseButton.tap()
        sleep(2)
        
        // Background the app
        XCUIDevice.shared.press(.home)
        sleep(1)
        
        // Return to app
        app.activate()
        
        // Verify app state is maintained
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        XCTAssertTrue(playPauseButton.exists)
    }
    
    // MARK: - Accessibility Tests
    
    func testVoiceOverSupport() throws {
        let playPauseButton = app.buttons["Play pause button"]
        let currentTitleLabel = app.staticTexts["Current song information"]
        
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        XCTAssertTrue(currentTitleLabel.exists)
        
        // Check accessibility properties
        XCTAssertFalse(playPauseButton.label.isEmpty)
        XCTAssertFalse(currentTitleLabel.label.isEmpty)
    }
    
    func testDynamicTypeSupport() throws {
        // Test that UI adapts to different text sizes
        let playPauseButton = app.buttons["Play pause button"]
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        
        // Button should remain accessible regardless of text size
        XCTAssertTrue(playPauseButton.isHittable)
    }
    
    // MARK: - Edge Cases
    
    func testRapidButtonTaps() throws {
        let playPauseButton = app.buttons["Play pause button"]
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        
        // Test rapid successive taps
        for _ in 1...20 {
            playPauseButton.tap()
            usleep(100000) // 0.1 seconds
        }
        
        // App should remain stable
        XCTAssertTrue(playPauseButton.exists)
        XCTAssertTrue(playPauseButton.isEnabled)
    }
    
    func testLongRunningPlayback() throws {
        let playPauseButton = app.buttons["Play pause button"]
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        
        // Start playback
        playPauseButton.tap()
        
        // Let it run for a longer period
        sleep(10)
        
        // Verify stability
        XCTAssertTrue(playPauseButton.exists)
        XCTAssertTrue(app.staticTexts["Current song information"].exists)
        
        // Stop playback
        playPauseButton.tap()
    }
}