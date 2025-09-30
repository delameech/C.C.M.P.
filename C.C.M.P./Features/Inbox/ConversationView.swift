import SwiftUI

struct ConversationView: View {
    let conversation: Conversation
    
    @EnvironmentObject var inboxStore: InboxStore
    @EnvironmentObject var authStore: AuthStore
    @State private var messageText = ""
    @FocusState private var messageFieldFocused: Bool
    
    var messages: [Message] {
        inboxStore.getMessages(for: conversation.id)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Messages List
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(messages) { message in
                            MessageBubbleView(
                                message: message,
                                isFromCurrentUser: message.senderId == authStore.currentUser?.id
                            )
                            .id(message.id)
                        }
                    }
                    .padding()
                }
                .onChange(of: messages.count) { _ in
                    if let lastMessage = messages.last {
                        withAnimation {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
            }
            
            // Message Composer
            if conversation.isOpen {
                Divider()
                
                HStack(spacing: 12) {
                    TextField("Type a message...", text: $messageText, axis: .vertical)
                        .textFieldStyle(.plain)
                        .focused($messageFieldFocused)
                        .lineLimit(1...4)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        #if os(iOS)
                        .background(Color(uiColor: .systemGray6))
                        #else
                        .background(Color(white: 0.95))
                        #endif
                        .cornerRadius(20)
                    
                    Button {
                        sendMessage()
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title2)
                            .foregroundColor(messageText.isEmpty ? .gray : .primaryAccent)
                    }
                    .disabled(messageText.isEmpty)
                }
                .padding()
            } else {
                Text("This conversation is closed")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                    .padding()
            }
        }
        .navigationTitle("Conversation")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .task {
            await inboxStore.loadMessages(for: conversation.id)
        }
    }
    
    private func sendMessage() {
        let text = messageText
        messageText = ""
        
        Task {
            _ = await inboxStore.sendMessage(
                conversationId: conversation.id,
                body: text
            )
        }
    }
}

struct MessageBubbleView: View {
    let message: Message
    let isFromCurrentUser: Bool
    
    var body: some View {
        HStack {
            if isFromCurrentUser { Spacer(minLength: 60) }
            
            VStack(alignment: isFromCurrentUser ? .trailing : .leading, spacing: 4) {
                if message.isSystemMessage {
                    // System Message
                    HStack(spacing: 8) {
                        Image(systemName: "info.circle.fill")
                            .font(.caption)
                        Text(message.body)
                            .font(.caption)
                    }
                    .foregroundColor(.textSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    #if os(iOS)
                    .background(Color(uiColor: .systemGray5))
                    #else
                    .background(Color(white: 0.9))
                    #endif
                    .cornerRadius(12)
                } else {
                    // User Message
                    Text(message.body)
                        .font(.body)
                        .foregroundColor(isFromCurrentUser ? .white : .textPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(isFromCurrentUser ? Color.primaryAccent : {
                            #if os(iOS)
                            Color(uiColor: .systemGray5)
                            #else
                            Color(white: 0.9)
                            #endif
                        }())
                        .cornerRadius(16)
                }
                
                Text(message.createdAt, style: .time)
                    .font(.caption2)
                    .foregroundColor(.textTertiary)
            }
            
            if !isFromCurrentUser { Spacer(minLength: 60) }
        }
    }
}

#Preview {
    NavigationStack {
        ConversationView(conversation: Conversation(
            id: UUID(),
            introId: UUID(),
            isOpen: true,
            createdAt: Date()
        ))
        .environmentObject(InboxStore(messagingService: SupabaseMessagingService(authService: SupabaseAuthService())))
        .environmentObject(AuthStore(
            authService: SupabaseAuthService(),
            verificationService: SupabaseVerificationService(authService: SupabaseAuthService())
        ))
    }
}
