import Foundation
import Combine

protocol MessagingService {
    func fetchConversations() async throws -> [Conversation]
    func fetchConversation(id: UUID) async throws -> Conversation
    func fetchMessages(conversationId: UUID) async throws -> [Message]
    func sendMessage(conversationId: UUID, draft: MessageDraft) async throws -> Message
    func subscribeToMessages(conversationId: UUID) -> AnyPublisher<Message, Never>
}

final class SupabaseMessagingService: MessagingService {
    private let authService: AuthService
    private var messageSubjects: [UUID: PassthroughSubject<Message, Never>] = [:]
    
    init(authService: AuthService) {
        self.authService = authService
    }
    
    func fetchConversations() async throws -> [Conversation] {
        guard authService.currentUser?.id != nil else {
            throw NSError(domain: "MessagingService", code: 401)
        }
        
        // TODO: Fetch conversations where user is buyer or rep
        // let conversations = try await supabase
        //     .from("conversation")
        //     .select("""
        //         *,
        //         intro_request!inner(
        //             buyer_id,
        //             rep_id
        //         )
        //     """)
        //     .or("intro_request.buyer_id.eq.\(userId),intro_request.rep_id.eq.\(userId)")
        //     .order("created_at", ascending: false)
        //     .execute()
        
        return []
    }
    
    func fetchConversation(id: UUID) async throws -> Conversation {
        // TODO: Fetch from Supabase
        // let conversation = try await supabase
        //     .from("conversation")
        //     .select()
        //     .eq("id", id)
        //     .single()
        //     .execute()
        
        throw NSError(domain: "MessagingService", code: 404)
    }
    
    func fetchMessages(conversationId: UUID) async throws -> [Message] {
        // TODO: Fetch from Supabase
        // let messages = try await supabase
        //     .from("message")
        //     .select()
        //     .eq("conversation_id", conversationId)
        //     .order("created_at", ascending: true)
        //     .execute()
        
        return []
    }
    
    func sendMessage(conversationId: UUID, draft: MessageDraft) async throws -> Message {
        guard authService.currentUser?.id != nil else {
            throw NSError(domain: "MessagingService", code: 401)
        }
        
        // TODO: Insert message
        // let message = try await supabase
        //     .from("message")
        //     .insert([
        //         "conversation_id": conversationId,
        //         "sender_id": senderId,
        //         "body": draft.body,
        //         "media_urls": draft.mediaUrls
        //     ])
        //     .single()
        //     .execute()
        
        throw NSError(domain: "MessagingService", code: 501)
    }
    
    func subscribeToMessages(conversationId: UUID) -> AnyPublisher<Message, Never> {
        // Get or create subject for this conversation
        let subject = messageSubjects[conversationId] ?? PassthroughSubject<Message, Never>()
        messageSubjects[conversationId] = subject
        
        // TODO: Subscribe to Supabase realtime
        // supabase
        //     .from("message:\(conversationId)")
        //     .on(.insert) { payload in
        //         if let message = try? JSONDecoder().decode(Message.self, from: payload.data) {
        //             subject.send(message)
        //         }
        //     }
        //     .subscribe()
        
        return subject.eraseToAnyPublisher()
    }
}
