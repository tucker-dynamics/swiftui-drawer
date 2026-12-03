import SwiftUI
import TuckerDrawer

/// A chat-style screen for trying the drawer: a list of chats in the drawer and the selected chat as main content.
struct ContentView: View {
    // Launch with `-DrawerDemoStartsOpen YES` to check the open drawer in screenshots.
    @State private var isDrawerOpen = UserDefaults.standard.bool(forKey: "DrawerDemoStartsOpen")
    @State private var selectedChat = Chat.samples[0]

    var body: some View {
        Drawer(isOpen: $isDrawerOpen) {
            ChatList(selection: $selectedChat) {
                isDrawerOpen = false
            }
        } content: {
            NavigationStack {
                ChatDetail(chat: selectedChat)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Chats", systemImage: "line.3.horizontal") {
                                isDrawerOpen = true
                            }
                        }
                    }
            }
        }
    }
}

private struct Chat: Identifiable, Hashable {
    let id: Int
    let title: String
    let messages: [String]

    static let samples: [Chat] = [
        Chat(id: 1, title: "Weekly meal plan", messages: [
            "Can you plan five high-protein dinners?",
            "Sure. Start with salmon, rice and broccoli on Monday.",
        ]),
        Chat(id: 2, title: "Grocery list", messages: [
            "What do I need for the week?",
            "Eggs, oats, spinach, chicken thighs and Greek yogurt.",
        ]),
        Chat(id: 3, title: "Breakfast ideas", messages: [
            "Something quick before work?",
            "Overnight oats with berries take five minutes the night before.",
        ]),
    ]
}

private struct ChatList: View {
    @Binding var selection: Chat
    let onSelect: () -> Void

    var body: some View {
        NavigationStack {
            List(Chat.samples) { chat in
                Button {
                    selection = chat
                    onSelect()
                } label: {
                    Text(chat.title)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .listRowBackground(chat == selection ? Color.secondary.opacity(0.15) : nil)
                .accessibilityAddTraits(chat == selection ? .isSelected : [])
            }
            .listStyle(.plain)
            .navigationTitle("Chats")
        }
    }
}

private struct ChatDetail: View {
    let chat: Chat

    var body: some View {
        List {
            ForEach(Array(chat.messages.enumerated()), id: \.offset) { _, message in
                Text(message)
            }
            Section {
                NavigationLink("Open a pushed screen") {
                    Text("Swipe from the leading edge to go back.")
                        .padding()
                        .navigationTitle("Pushed screen")
                }
            }
        }
        .navigationTitle(chat.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ContentView()
}
