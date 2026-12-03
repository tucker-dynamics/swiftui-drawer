import CoreGraphics
import Testing
@testable import TuckerDrawer

struct DrawerLayoutTests {
    @Test func coversMostOfAnIPhoneScreen() {
        let layout = DrawerLayout(containerWidth: 400, usesAccessibilityTextSize: false)
        #expect(layout.drawerWidth == 400 * DrawerLayout.widthFraction)
    }

    @Test func staysNarrowOnAnIPad() {
        let layout = DrawerLayout(containerWidth: 1024, usesAccessibilityTextSize: false)
        #expect(layout.drawerWidth == DrawerLayout.maximumWidth)
    }

    @Test func growsForAccessibilityTextSizes() {
        let layout = DrawerLayout(containerWidth: 1024, usesAccessibilityTextSize: true)
        #expect(layout.drawerWidth == 1024 * DrawerLayout.accessibilityWidthFraction)
    }

    @Test func followsTheOpenStateWithoutADrag() {
        let layout = DrawerLayout(containerWidth: 400, usesAccessibilityTextSize: false)
        #expect(layout.progress(isOpen: false, translation: 0) == 0)
        #expect(layout.progress(isOpen: true, translation: 0) == 1)
    }

    @Test func followsADrag() {
        let layout = DrawerLayout(containerWidth: 400, usesAccessibilityTextSize: false)
        let half = layout.drawerWidth / 2
        #expect(layout.progress(isOpen: false, translation: half) == 0.5)
        #expect(layout.progress(isOpen: true, translation: -half) == 0.5)
    }

    @Test func staysBetweenClosedAndOpen() {
        let layout = DrawerLayout(containerWidth: 400, usesAccessibilityTextSize: false)
        #expect(layout.progress(isOpen: false, translation: -100) == 0)
        #expect(layout.progress(isOpen: true, translation: 1000) == 1)
    }

    @Test func settlesOnTheNearerSideOfThePredictedEnd() {
        let layout = DrawerLayout(containerWidth: 400, usesAccessibilityTextSize: false)
        let width = layout.drawerWidth
        #expect(layout.shouldOpen(isOpen: false, predictedTranslation: width * 0.6))
        #expect(!layout.shouldOpen(isOpen: false, predictedTranslation: width * 0.4))
        #expect(!layout.shouldOpen(isOpen: true, predictedTranslation: -width * 0.6))
        #expect(layout.shouldOpen(isOpen: true, predictedTranslation: -width * 0.4))
    }

    @Test func handlesAnEmptyContainer() {
        let layout = DrawerLayout(containerWidth: 0, usesAccessibilityTextSize: false)
        #expect(layout.drawerWidth == 0)
        #expect(layout.progress(isOpen: true, translation: 50) == 1)
        #expect(layout.progress(isOpen: false, translation: 50) == 0)
    }
}
