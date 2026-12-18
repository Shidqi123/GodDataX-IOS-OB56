import SwiftUI
import UIKit

struct ContentView: View {
    @ObservedObject var authService = AuthService.shared
    @State private var selectedTab: Int = 0
    @State private var isModalActive: Bool = false
    
    // Circular Reveal launch state when IPA boots on user's iPhone
    @State private var revealProgress: CGFloat = 0.0
    @State private var isLaunchFinished: Bool = false
    @State private var emblemScale: CGFloat = 0.78
    @State private var emblemOpacity: Double = 1.0
    
    var body: some View {
        ZStack {
            // Deep launch base behind the Circular Reveal mask
            Color(hex: "131519")
                .ignoresSafeArea()
            
            // Main App Shell revealed radially from center
            ZStack {
                // Requested Slate Grey Theme Background (#32353C)
                Color(hex: "32353C")
                    .ignoresSafeArea()
                
                if !authService.isAuthenticated {
                    LoginView()
                        .transition(.opacity)
                } else {
                    VStack(spacing: 14) {
                        // Top User Profile + iOS Liquid Glass Navbar header
                        VStack(spacing: 14) {
                            TopUserProfileHeader()
                            LiquidGlassSegmentedNavBar(selectedTab: $selectedTab)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                        .blur(radius: isModalActive ? 4 : 0)
                        .allowsHitTesting(!isModalActive)
                        
                        // Active Tab View Body
                        ZStack {
                            if selectedTab == 0 {
                                MainDashboardView(isModalActive: $isModalActive)
                                    .transition(.opacity)
                            } else if selectedTab == 1 {
                                StatusProfileView(isModalActive: $isModalActive)
                                    .transition(.opacity)
                            } else {
                                FeaturesView()
                                    .transition(.opacity)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .transition(.opacity)
                }
            }
            .clipShape(
                CircularRevealMaskShape(progress: isLaunchFinished ? 1.0 : revealProgress)
            )
            
            // Center GDX Pixel Launch Icon (squircle, no round circle) during Circular Reveal opening
            if !isLaunchFinished {
                ZStack {
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 96, height: 96)
                        .padding(8)
                        .background(Color.black)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(Color.white.opacity(0.28), lineWidth: 1.5)
                        )
                        .shadow(color: Color.black.opacity(0.45), radius: 16, x: 0, y: 8)
                        .scaleEffect(emblemScale)
                        .opacity(emblemOpacity)
                }
                .allowsHitTesting(false)
            }
        }
        .onAppear {
            runCircularRevealLaunch()
        }
        .animation(.easeInOut(duration: 0.28), value: authService.isAuthenticated)
    }
    
    private func runCircularRevealLaunch() {
        if UIAccessibility.isReduceMotionEnabled {
            revealProgress = 1.0
            emblemOpacity = 0.0
            isLaunchFinished = true
            return
        }
        
        withAnimation(.interpolatingSpring(stiffness: 280, damping: 22)) {
            emblemScale = 1.04
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            withAnimation(.timingCurve(0.22, 1.0, 0.36, 1.0, duration: 0.58)) {
                revealProgress = 1.0
            }
            withAnimation(.easeOut(duration: 0.30)) {
                emblemScale = 1.32
                emblemOpacity = 0.0
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.78) {
            isLaunchFinished = true
        }
    }
}
