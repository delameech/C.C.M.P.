import SwiftUI

struct InboxView: View {
    @EnvironmentObject var inboxStore: InboxStore
    
    var body: some View {
        NavigationStack {
            Group {
                if inboxStore.isLoading && inboxStore.conversations.isEmpty {
                    ProgressView()
                } else if inboxStore.conversations.isEmpty {
                    EmptyStateView(
                        icon: "tray",
                        title: "No Conversations",
                        message: "Request introductions to start conversations with growers"
                    )
                } else {
                    List(inboxStore.conversations) { conversation in
                        NavigationLink(value: conversation) {
                            ConversationRowView(conversation: conversation)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Inbox")
            .navigationDestination(for: Conversation.self) { conversation in
                ConversationView(conversation: conversation)
            }
            .refreshable {
                await inboxStore.loadConversations()
            }
            .task {
                if inboxStore.conversations.isEmpty {
                    await inboxStore.loadConversations()
                }
            }
        }
    }
}

struct ConversationRowView: View {
    let conversation: Conversation
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "bubble.left.and.bubble.right.fill")
                .font(.title3)
                .foregroundColor(.primaryAccent)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Conversation #\(conversation.id.uuidString.prefix(8))")
                    .font(.body)
                    .fontWeight(.medium)
                
                Text(conversation.isOpen ? "Active" : "Closed")
                    .font(.caption)
                    .foregroundColor(conversation.isOpen ? .green : .gray)
            }
            
            Spacer()
            
            Text(conversation.createdAt, style: .relative)
                .font(.caption)
                .foregroundColor(.textTertiary)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    InboxView()
        .environmentObject(InboxStore(messagingService: SupabaseMessagingService(authService: SupabaseAuthService())))
}
