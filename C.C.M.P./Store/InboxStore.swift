import Foundation
import SwiftUI
import Combine

@MainActor
final class InboxStore: ObservableObject {
    @Published var conversations: [Conversation] = []
    @Published var messages: [UUID: [Message]] = [:]  // conversationId -> messages
    @Published var isLoading = false
    @Published var error: String?
    
    private let messagingService: MessagingService
    private var cancellables = Set<AnyCancellable>()
    
    init(messagingService: MessagingService) {
        self.messagingService = messagingService
    }
    
    func loadConversations() async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            conversations = try await messagingService.fetchConversations()
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func loadMessages(for conversationId: UUID) async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            let msgs = try await messagingService.fetchMessages(conversationId: conversationId)
            messages[conversationId] = msgs
            
            // Subscribe to real-time updates
            subscribeToConversation(conversationId)
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func sendMessage(conversationId: UUID, body: String, mediaUrls: [String] = []) async -> Bool {
        error = nil
        
        let draft = MessageDraft(body: body, mediaUrls: mediaUrls)
        
        do {
            let message = try await messagingService.sendMessage(conversationId: conversationId, draft: draft)
            
            // Optimistically add to local state
            if messages[conversationId] != nil {
                messages[conversationId]?.append(message)
            } else {
                messages[conversationId] = [message]
            }
            
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
    
    private func subscribeToConversation(_ conversationId: UUID) {
        messagingService.subscribeToMessages(conversationId: conversationId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newMessage in
                guard let self = self else { return }
                if self.messages[conversationId] != nil {
                    self.messages[conversationId]?.append(newMessage)
                } else {
                    self.messages[conversationId] = [newMessage]
                }
            }
            .store(in: &cancellables)
    }
    
    func getMessages(for conversationId: UUID) -> [Message] {
        messages[conversationId] ?? []
    }
}
