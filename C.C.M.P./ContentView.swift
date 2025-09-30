//
//  ContentView.swift
//  C.C.M.P.
//
//  Created by Dimitri Lupescu on 9/29/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authStore: AuthStore
    
    var body: some View {
        Group {
            if authStore.isAuthenticated {
                MainTabView()
            } else {
                WelcomeView()
            }
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var authStore: AuthStore
    
    var body: some View {
        TabView {
            HomeFeedView()
                .tabItem {
                    Label("Discover", systemImage: "leaf.circle")
                }
            
            InboxView()
                .tabItem {
                    Label("Inbox", systemImage: "bubble.left.and.bubble.right")
                }
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle")
                }
            
            // Show moderation tab only for authorized users
            if authStore.currentUser?.canModerate == true {
                ModerationView()
                    .tabItem {
                        Label("Moderation", systemImage: "shield.checkered")
                    }
            }
        }
        .tint(.primaryAccent)
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthStore(
            authService: SupabaseAuthService(),
            verificationService: SupabaseVerificationService(authService: SupabaseAuthService())
        ))
        .environmentObject(DiscoverStore(
            listingsService: SupabaseListingsService(authService: SupabaseAuthService())
        ))
        .environmentObject(ProfileStore(
            listingsService: SupabaseListingsService(authService: SupabaseAuthService()),
            authService: SupabaseAuthService()
        ))
        .environmentObject(InboxStore(
            messagingService: SupabaseMessagingService(authService: SupabaseAuthService())
        ))
        .environmentObject(ModerationStore(
            moderationService: SupabaseModerationService(authService: SupabaseAuthService()),
            verificationService: SupabaseVerificationService(authService: SupabaseAuthService())
        ))
}