# Tucker's Drawer

A side drawer for SwiftUI that feels native, like the ones in the Claude and ChatGPT iOS apps.

## Goals

- Share the left swipe with the system back gesture.
- Support VoiceOver, Reduce Motion, and Dynamic Type.
- Become a real sidebar on iPad.
- Keep up with each new iOS design.
- Stay small: just the drawer and its iPad sidebar mode.

## Requirements

- iOS 26 or later, on iPhone and iPad
- Xcode 26 or later (the package uses Swift tools 6.2)

## Installation

In Xcode, choose **File > Add Package Dependencies**, enter this URL and pick a version:

```
https://github.com/tucker-dynamics/swiftui-drawer.git
```

Then add the **TuckerDrawer** library to your app target.

In a `Package.swift` file:

```swift
.package(url: "https://github.com/tucker-dynamics/swiftui-drawer.git", from: "0.1.0")
```

and add `.product(name: "TuckerDrawer", package: "swiftui-drawer")` to your target's dependencies.

## Usage

```swift
import SwiftUI
import TuckerDrawer

struct ContentView: View {
    @State private var isDrawerOpen = false

    var body: some View {
        Drawer(isOpen: $isDrawerOpen) {
            ChatList()
        } content: {
            NavigationStack {
                ChatView()
                    .toolbar {
                        Button("Chats", systemImage: "line.3.horizontal") {
                            isDrawerOpen = true
                        }
                    }
            }
        }
    }
}
```

People can open the drawer by dragging the main content toward the trailing edge, and close it by dragging it back or tapping the dimmed content. Setting `isOpen` opens or closes it with an animation.

Accessibility:

- **VoiceOver:** while the drawer is open, VoiceOver stays inside it, and the escape gesture (a two-finger Z) closes it.
- **Reduce Motion:** the drawer fades in place instead of sliding.
- **Dynamic Type:** the drawer gets wider at accessibility text sizes.
- **Right-to-left languages:** the drawer opens from the right.

The drawer's content is removed while the drawer is closed, so VoiceOver can't reach it, and is created again each time it opens. Keep state that should last, such as a scroll position or a search query, outside the drawer's content.

## Current limitations

This is an early version. The goals above that aren't done yet:

- **Back gesture:** dragging to open works anywhere on the main content, including on a pushed screen, where it competes with the system back swipe. It also competes with leading swipe actions on list rows.
- **iPad sidebar:** on iPad, the drawer slides over the content like on iPhone, at most 360 points wide. It doesn't turn into a sidebar yet.

## Development

Open `Package.swift` in Xcode to work on the library. To try the drawer in a running app, open `Demo/DrawerDemo.xcodeproj` and run the **DrawerDemo** scheme. The demo uses the package from this folder, so changes show up right away.

To run the package tests and the demo's UI tests on a simulator that the script creates and then deletes:

```bash
bash scripts/test.sh
```

### Working on the drawer and an app together

To try changes in an app that depends on this package, without publishing a version first:

1. Clone this repository next to the app.
2. Drag the cloned folder into the app's Xcode project. Xcode uses the local copy in place of the version from GitHub.
3. Before committing the app, remove that folder from the project. Don't commit the local override.
4. When the change is ready, merge it here, tag a new version, and update the app to that version.

## License

MIT. See [LICENSE](LICENSE).
