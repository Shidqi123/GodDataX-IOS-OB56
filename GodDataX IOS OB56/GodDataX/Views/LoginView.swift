import SwiftUI

struct LoginView: View {
    @ObservedObject var authService = AuthService.shared
    @State private var inputKey: String = ""
    @State private var hasAppeared: Bool = false
    @State private var shakeOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Matte Slate Grey Theme Background (#32353C)
            Color(hex: "32353C")
                .ignoresSafeArea()
            
            VStack(spacing: 26) {
                Spacer()
                
                // Transparent GDX App Logo (NO black background box, clean floating pixel art + GDX)
                VStack(spacing: 12) {
                    Image("logo")
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 146, height: 146)
                        .shadow(color: Color.black.opacity(0.38), radius: 14, x: 0, y: 8)
                        .scaleEffect(hasAppeared ? 1.0 : 0.86)
                        .opacity(hasAppeared ? 1.0 : 0.0)
                    
                    Text("GodDataX iOS")
                        .font(.rajdhani(32, weight: .bold))
                        .foregroundColor(.white)
                        .opacity(hasAppeared ? 1.0 : 0.0)
                        .offset(y: hasAppeared ? 0 : 8)
                }
                
                GlassCard(borderColor: Color.white.opacity(0.14), cornerRadius: 20) {
                    VStack(spacing: 16) {
                        HStack(spacing: 12) {
                            Image(systemName: "key.fill")
                                .foregroundColor(Color(hex: "FF2934"))
                                .font(.system(size: 15, weight: .bold))
                            
                            // Visible TextField so user sees exact license characters (case-insensitive matching in AuthService)
                            TextField("Masukkan Kunci Lisensi", text: $inputKey)
                                .font(.rajdhani(16.5, weight: .semibold))
                                .foregroundColor(.white)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                            
                            if !inputKey.isEmpty {
                                Button(action: {
                                    withAnimation(.easeOut(duration: 0.15)) {
                                        inputKey = ""
                                    }
                                }) {
                                    Text("Hapus")
                                        .font(.system(size: 11.5, weight: .semibold))
                                        .foregroundColor(Color(hex: "D1D5DB"))
                                        .padding(.horizontal, 10)
                                        .frame(minHeight: 32)
                                        .background(
                                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                                .fill(Color(hex: "24272D"))
                                        )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 14)
                        .frame(minHeight: 52)
                        .background(Color(hex: "1A1C21"))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.white.opacity(0.12), lineWidth: 1)
                        )
                        
                        if let error = authService.errorMessage {
                            Text(error)
                                .font(.system(size: 12.5, weight: .semibold))
                                .foregroundColor(Color(hex: "FCA5A5"))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 4)
                                .transition(.opacity.combined(with: .scale(scale: 0.96)))
                        }
                        
                        Button(action: handleLogin) {
                            HStack(spacing: 8) {
                                if authService.isVerifying {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Text("Verifikasi & Masuk Menu")
                                        .font(.rajdhani(17, weight: .bold))
                                }
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color(hex: "D91B24"))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .shadow(color: Color(hex: "D91B24").opacity(0.35), radius: 10, y: 4)
                        }
                        .buttonStyle(TactileScaleButtonStyle())
                        .disabled(authService.isVerifying)
                    }
                }
                .padding(.horizontal, 24)
                .offset(x: shakeOffset, y: hasAppeared ? 0 : 16)
                .opacity(hasAppeared ? 1.0 : 0.0)
                
                Spacer()
                Spacer()
            }
        }
        .onAppear {
            if UIAccessibility.isReduceMotionEnabled {
                hasAppeared = true
            } else {
                withAnimation(.spring(response: 0.48, dampingFraction: 0.80)) {
                    hasAppeared = true
                }
            }
        }
    }
    
    private func handleLogin() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        authService.login(key: inputKey) { success, _ in
            if !success {
                let errorGen = UINotificationFeedbackGenerator()
                errorGen.notificationOccurred(.error)
                triggerErrorShake()
            } else {
                let successGen = UINotificationFeedbackGenerator()
                successGen.notificationOccurred(.success)
            }
        }
    }
    
    private func triggerErrorShake() {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        withAnimation(.linear(duration: 0.06)) { shakeOffset = -9 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.06) {
            withAnimation(.linear(duration: 0.06)) { shakeOffset = 9 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            withAnimation(.linear(duration: 0.06)) { shakeOffset = -6 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            withAnimation(.spring(response: 0.22, dampingFraction: 0.65)) { shakeOffset = 0 }
        }
    }
}
