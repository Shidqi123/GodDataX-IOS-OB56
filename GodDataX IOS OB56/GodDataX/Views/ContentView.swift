import SwiftUI
import UIKit

final class ModalCoordinator: ObservableObject {
    static let shared = ModalCoordinator()
    
    @Published var selectedGame: GameLaunchInfo? = nil
    @Published var activeNotice: DashboardNotice? = nil
    @Published var showingLanguageSheet: Bool = false
    @Published var showingSystemSettingsSheet: Bool = false
    
    var isAnyModalActive: Bool {
        selectedGame != nil || activeNotice != nil || showingLanguageSheet || showingSystemSettingsSheet
    }
    
    func openGame(_ game: GameLaunchInfo) {
        withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
            activeNotice = nil
            showingLanguageSheet = false
            showingSystemSettingsSheet = false
            selectedGame = game
        }
    }
    
    func showNotice(title: String, message: String) {
        withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
            selectedGame = nil
            showingLanguageSheet = false
            showingSystemSettingsSheet = false
            activeNotice = DashboardNotice(title: title, message: message)
        }
    }
    
    func openLanguageSheet() {
        withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
            selectedGame = nil
            activeNotice = nil
            showingSystemSettingsSheet = false
            showingLanguageSheet = true
        }
    }
    
    func openSystemSettingsSheet() {
        withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
            selectedGame = nil
            activeNotice = nil
            showingLanguageSheet = false
            showingSystemSettingsSheet = true
        }
    }
    
    func dismissAll() {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
            selectedGame = nil
            activeNotice = nil
            showingLanguageSheet = false
            showingSystemSettingsSheet = false
        }
    }
}

struct ContentView: View {
    @ObservedObject var authService = AuthService.shared
    @ObservedObject var modal = ModalCoordinator.shared
    @State private var selectedTab: Int = 0
    @State private var tabSlideDirection: CGFloat = 1.0
    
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
                        
                        // Active Tab View Body with directional fluid transition
                        ZStack {
                            if selectedTab == 0 {
                                MainDashboardView()
                                    .transition(directionalTabTransition)
                            } else if selectedTab == 1 {
                                StatusProfileView()
                                    .transition(directionalTabTransition)
                            } else {
                                FeaturesView()
                                    .transition(directionalTabTransition)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .blur(radius: modal.isAnyModalActive ? 5 : 0)
                    .allowsHitTesting(!modal.isAnyModalActive)
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))
                }
            }
            .scaleEffect(isLaunchFinished ? 1.0 : contentEntranceScale)
            
            // Full-Screen Dimmed Backdrop (NO horizontal cut line below navbar!)
            if modal.isAnyModalActive {
                Color.black.opacity(0.60)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        modal.dismissAll()
                    }
                    .zIndex(10)
            }
            
            if let game = modal.selectedGame {
                VStack(spacing: 0) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            modal.dismissAll()
                        }
                    GameLaunchSheet(game: game) {
                        modal.dismissAll()
                    }
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(20)
            }
            
            if modal.showingLanguageSheet {
                VStack(spacing: 0) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            modal.dismissAll()
                        }
                    LanguagePickerSheet(onDismiss: {
                        modal.dismissAll()
                    })
                }
                .ignoresSafeArea(.all, edges: .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(22)
            }
            
            if modal.showingSystemSettingsSheet {
                VStack(spacing: 0) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            modal.dismissAll()
                        }
                    SystemExtraSettingsSheet(onDismiss: {
                        modal.dismissAll()
                    })
                }
                .ignoresSafeArea(.all, edges: .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(25)
            }
            
            if let notice = modal.activeNotice {
                VStack(spacing: 0) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            modal.dismissAll()
                        }
                    BottomNoticeCard(
                        title: notice.title,
                        message: notice.message
                    ) {
                        modal.dismissAll()
                    }
                }
                .ignoresSafeArea(.all, edges: .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(30)
            }
            
            // Circular Reveal Launch Curtain + Floating Transparent GDX Emblem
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
                .zIndex(50)
            }
        }
        .onAppear {
            runCircularRevealLaunch()
        }
        .animation(.spring(response: 0.42, dampingFraction: 0.82), value: authService.isAuthenticated)
        .animation(.spring(response: 0.36, dampingFraction: 0.82), value: modal.isAnyModalActive)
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
        
        withAnimation(.spring(response: 0.34, dampingFraction: 0.72)) {
            emblemScale = 1.04
            emblemOpacity = 1.0
        }
        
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
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.94) {
            isLaunchFinished = true
        }
    }
}
