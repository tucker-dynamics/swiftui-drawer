import CoreGraphics

/// The drawer's size and how far open it is, kept apart from the view so it can be tested.
struct DrawerLayout: Equatable {
    /// The widest the drawer gets at regular text sizes, so it doesn't fill an iPad screen.
    static let maximumWidth: CGFloat = 360
    /// The share of the container the drawer covers at regular text sizes.
    static let widthFraction: CGFloat = 0.82
    /// The share of the container the drawer covers at accessibility text sizes, which need more room.
    static let accessibilityWidthFraction: CGFloat = 0.92

    let drawerWidth: CGFloat

    init(containerWidth: CGFloat, usesAccessibilityTextSize: Bool) {
        let width = usesAccessibilityTextSize
            ? containerWidth * Self.accessibilityWidthFraction
            : min(containerWidth * Self.widthFraction, Self.maximumWidth)
        drawerWidth = max(width, 0)
    }

    /// How far open the drawer is, from 0 (closed) to 1 (open).
    ///
    /// - Parameter translation: How far a drag has moved toward the open position, in points.
    ///   Negative values move toward closed.
    func progress(isOpen: Bool, translation: CGFloat) -> CGFloat {
        guard drawerWidth > 0 else { return isOpen ? 1 : 0 }
        let start: CGFloat = isOpen ? drawerWidth : 0
        return min(max((start + translation) / drawerWidth, 0), 1)
    }

    /// Whether a drag that ends with this predicted translation should leave the drawer open.
    ///
    /// Using the predicted end, rather than where the finger lifted, lets a short flick open or close it.
    func shouldOpen(isOpen: Bool, predictedTranslation: CGFloat) -> Bool {
        progress(isOpen: isOpen, translation: predictedTranslation) >= 0.5
    }
}
