import SwiftUI
import UIKit

struct ContentView: View {
    @ObservedObject var authService = AuthService.shared
    @State private var selectedTab: Int = 0
    @State private var tabSlideDirection: CGFloat = 1.0
    @State private var isModalActive: Bool = false
    
    // 120Hz GPU-friendly Circular Reveal launch portal state
    @State private var revealProgress: CGFloat = 0.0
    @State private var isLaunchFinished: Bool = false
    @State private var emblemScale: CGFloat = 0.72
    @State private var emblemOpacity: Double = 0.0
    @State private var rimOpacity: Double = 0.0
    @State private var contentEntranceScale: CGFloat = 0.96
    
    var body: some View {
        ZStack {
            // Requested Matte Slate Grey Theme Background (#32353C)
            Color(hex: "32353C")
                .ignoresSafeArea()
            
            // Main Application Layer (Login or Authenticated Menu)
            ZStack {
                if !authService.isAuthenticated {
                    LoginView()
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                } else {
                    VStack(spacing: 14) {
                        // Top User Profile + iOS Liquid Glass Navbar Header
                        VStack(spacing: 14) {
                            TopUserProfileHeader()
                            LiquidGlassSegmentedNavBar(
                                selectedTab: $selectedTab,
                                onSelectTab: { newIndex in
                                    tabSlideDirection = newIndex >= selectedTab ? 1.0 : -1.0
                                    selectedTab = newIndex
                                }
                            )
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                        .blur(radius: isModalActive ? 4 : 0)
                        .allowsHitTesting(!isModalActive)
                        
                        // Active Tab View Body with directional fluid transition
                        ZStack {
                            if selectedTab == 0 {
                                MainDashboardView(isModalActive: $isModalActive)
                                    .transition(directionalTabTransition)
                            } else if selectedTab == 1 {
                                StatusProfileView(isModalActive: $isModalActive)
                                    .transition(directionalTabTransition)
                            } else {
                                FeaturesView()
                                    .transition(directionalTabTransition)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))
                }
            }
            .scaleEffect(isLaunchFinished ? 1.0 : contentEntranceScale)
            
            // Circular Reveal Launch Curtain + Floating Transparent GDX Emblem (zero black background box!)
            if !isLaunchFinished {
                ZStack {
                    ReverseCircularRevealShape(progress: revealProgress)
                        .fill(Color(hex: "131519"), style: FillStyle(eoFill: true))
                        .ignoresSafeArea()
                    
                    CircularRevealRimShape(progress: revealProgress)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.65),
                                    Color(hex: "D91B24").opacity(0.75),
                                    Color.white.opacity(0.35)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2.2
                        )
                        .ignoresSafeArea()
                        .opacity(rimOpacity)
                    
                    Image("logo")
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 138, height: 138)
                        .shadow(color: Color(hex: "D91B24").opacity(0.35), radius: 20, x: 0, y: 6)
                        .scaleEffect(emblemScale)
                        .opacity(emblemOpacity)
                }
                .compositingGroup()
                .allowsHitTesting(false)
            }
        }
        .onAppear {
            runCircularRevealLaunch()
        }
        .animation(.spring(response: 0.42, dampingFraction: 0.82), value: authService.isAuthenticated)
    }
    
    private var directionalTabTransition: AnyTransition {
        .asymmetric(
            insertion: .opacity.combined(with: .offset(x: tabSlideDirection * 18)),
            removal: .opacity.combined(with: .offset(x: -tabSlideDirection * 18))
        )
    }
    
    private func runCircularRevealLaunch() {
        if UIAccessibility.isReduceMotionEnabled {
            revealProgress = 1.0
            emblemOpacity = 0.0
            contentEntranceScale = 1.0
            isLaunchFinished = true
            return
        }
        
        // Beat 1: Transparent GDX emblem springs crisply into center
        withAnimation(.spring(response: 0.34, dampingFraction: 0.72)) {
            emblemScale = 1.04
            emblemOpacity = 1.0
        }
        
        // Beat 2: Radial Circular Reveal iris bursts open from center (0 -> full screen) with glass shockwave rim
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.26) {
            rimOpacity = 0.9
            withAnimation(.timingCurve(0.16, 1.0, 0.30, 1.0, duration: 0.66)) {
                revealProgress = 1.0
                contentEntranceScale = 1.0
            }
            withAnimation(.easeOut(duration: 0.34)) {
                emblemScale = 1.24
                emblemOpacity = 0.0
            }
            withAnimation(.easeOut(duration: 0.56)) {
                rimOpacity = 0.0
            }
        }
        
        // Beat 3: Remove launch overlay once reveal completes
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.94) {
            isLaunchFinished = true
        }
    }
}
