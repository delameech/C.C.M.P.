//
//  C_C_M_P_App.swift
//  C.C.M.P.
//
//  Created by Dimitri Lupescu on 9/29/25.
//

import SwiftUI

@main
struct TCMPApp: App {
    // Initialize services
    private let authService = SupabaseAuthService()
    
    // Create service dependencies
    private var listingsService: ListingsService {
        SupabaseListingsService(authService: authService)
    }
    
    private var messagingService: MessagingService {
        SupabaseMessagingService(authService: authService)
    }
    
    private var verificationService: VerificationService {
        SupabaseVerificationService(authService: authService)
    }
    
    private var moderationService: ModerationService {
        SupabaseModerationService(authService: authService)
    }
    
    // Create stores
    @StateObject private var authStore: AuthStore
    @StateObject private var discoverStore: DiscoverStore
    @StateObject private var profileStore: ProfileStore
    @StateObject private var inboxStore: InboxStore
    @StateObject private var moderationStore: ModerationStore
    
    init() {
        let auth = SupabaseAuthService()
        let listings = SupabaseListingsService(authService: auth)
        let messaging = SupabaseMessagingService(authService: auth)
        let verification = SupabaseVerificationService(authService: auth)
        let moderation = SupabaseModerationService(authService: auth)
        
        _authStore = StateObject(wrappedValue: AuthStore(
            authService: auth,
            verificationService: verification
        ))
        _discoverStore = StateObject(wrappedValue: DiscoverStore(
            listingsService: listings
        ))
        _profileStore = StateObject(wrappedValue: ProfileStore(
            listingsService: listings,
            authService: auth
        ))
        _inboxStore = StateObject(wrappedValue: InboxStore(
            messagingService: messaging
        ))
        _moderationStore = StateObject(wrappedValue: ModerationStore(
            moderationService: moderation,
            verificationService: verification
        ))
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authStore)
                .environmentObject(discoverStore)
                .environmentObject(profileStore)
                .environmentObject(inboxStore)
                .environmentObject(moderationStore)
        }
    }
}
