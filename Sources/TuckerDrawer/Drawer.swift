import SwiftUI

/// A container that slides a drawer in from the leading edge and pushes its main content aside.
///
/// ```swift
/// @State private var isDrawerOpen = false
///
/// var body: some View {
///     Drawer(isOpen: $isDrawerOpen) {
///         ChatList()
///     } content: {
///         NavigationStack {
///             ChatView()
///                 .toolbar {
///                     Button("Chats", systemImage: "line.3.horizontal") {
///                         isDrawerOpen = true
///                     }
///                 }
///         }
///     }
/// }
/// ```
///
/// People can open the drawer by dragging the main content toward the trailing edge, and close it by
/// dragging it back, tapping the dimmed content or, with VoiceOver, using the escape gesture.
/// With Reduce Motion on, the drawer fades in place instead of sliding.
///
/// The drawer's content is removed while the drawer is closed, so VoiceOver can't reach it, and is
/// created again when the drawer opens. Keep state that should last, such as a scroll position or a
/// search query, outside the drawer's content.
public struct Drawer<DrawerContent: View, Content: View>: View {
    @Binding private var isOpen: Bool
    private let drawerContent: DrawerContent
    private let content: Content

    @GestureState(reset: { _, transaction in transaction.animation = drawerAnimation })
    private var dragTranslation: CGFloat = 0

    /// Keeps the drawer's content in place while it animates closed.
    @State private var keepsDrawerContent: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Creates a drawer container.
    ///
    /// - Parameters:
    ///   - isOpen: Whether the drawer is open. Set it to open or close the drawer with an animation.
    ///   - drawer: The drawer's content, such as a list of destinations.
    ///   - content: The main content.
    public init(
        isOpen: Binding<Bool>,
        @ViewBuilder drawer: () -> DrawerContent,
        @ViewBuilder content: () -> Content
    ) {
        _isOpen = isOpen
        _keepsDrawerContent = State(initialValue: isOpen.wrappedValue)
        drawerContent = drawer()
        self.content = content()
    }

    public var body: some View {
        GeometryReader { proxy in
            let layout = DrawerLayout(
                containerWidth: proxy.size.width,
                usesAccessibilityTextSize: dynamicTypeSize.isAccessibilitySize
            )
            let progress = layout.progress(isOpen: isOpen, translation: dragTranslation)
            // Offsets don't flip for right-to-left languages, so flip them here.
            let direction: CGFloat = layoutDirection == .rightToLeft ? -1 : 1

            ZStack(alignment: .leading) {
                content
                    .offset(x: reduceMotion ? 0 : layout.drawerWidth * progress * direction)
                    .accessibilityHidden(isOpen)

                Color.black
                    .opacity(0.2 * progress)
                    .ignoresSafeArea()
                    .contentShape(.rect)
                    .onTapGesture { close() }
                    .allowsHitTesting(isOpen)
                    .accessibilityHidden(true)

                // Hiding the content from accessibility doesn't reach UIKit-backed views such as
                // lists, so the content is removed instead once the drawer has closed.
                if keepsDrawerContent || !isSettledClosed {
                    drawerContent
                        .frame(width: layout.drawerWidth)
                        .frame(maxHeight: .infinity)
                        .background(.background)
                        .offset(x: reduceMotion ? 0 : -layout.drawerWidth * (1 - progress) * direction)
                        .opacity(reduceMotion ? progress : 1)
                        .allowsHitTesting(isOpen)
                        .accessibilityElement(children: .contain)
                        .accessibilityAddTraits(isOpen ? .isModal : [])
                        .accessibilityAction(.escape) { close() }
                        .accessibilityHidden(!isOpen)
                        .transition(.identity)
                }
            }
            .simultaneousGesture(dragGesture(layout: layout, direction: direction))
            .animation(drawerAnimation, value: isOpen)
            .task(id: isSettledClosed) {
                guard isSettledClosed else {
                    keepsDrawerContent = true
                    return
                }
                // Let the closing animation finish before removing the content.
                try? await Task.sleep(for: .seconds(0.5))
                if !Task.isCancelled {
                    keepsDrawerContent = false
                }
            }
        }
    }

    /// Whether the drawer is closed with no drag in progress.
    private var isSettledClosed: Bool {
        !isOpen && dragTranslation == 0
    }

    private func dragGesture(layout: DrawerLayout, direction: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .updating($dragTranslation) { value, translation, _ in
                // Leave mostly vertical drags to scroll views.
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                translation = value.translation.width * direction
            }
            .onEnded { value in
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                let opens = layout.shouldOpen(
                    isOpen: isOpen,
                    predictedTranslation: value.predictedEndTranslation.width * direction
                )
                if opens != isOpen {
                    isOpen = opens
                }
            }
    }

    private func close() {
        isOpen = false
    }

}

private let drawerAnimation = Animation.spring(duration: 0.35, bounce: 0)
