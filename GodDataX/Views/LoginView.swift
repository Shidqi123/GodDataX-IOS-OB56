import SwiftUI

struct LoginView: View {
    @ObservedObject var authService = AuthService.shared
    @State private var inputKey: String = ""
    @State private var logoPulse: Bool = false
    
    var body: some View {
        ZStack {
            // 1. Red-to-Black Gradient Background (Matching Inspiration Image)
            LinearGradient(
                gradient: Gradient(stops: [
                    .init(color: Color(hex: "B80006"), location: 0.0),
                    .init(color: Color(hex: "5A0003"), location: 0.32),
                    .init(color: Color(hex: "140203"), location: 0.60),
                    .init(color: Color(hex: "08080C"), location: 0.85),
                    .init(color: Color(hex: "050508"), location: 1.0)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer(minLength: 40)
                
                // 2. Upper Brand Hero Section (Clean Logo Without Background + GodDataX iOS)
                VStack(spacing: 14) {
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 135, height: 135)
                        .scaleEffect(logoPulse ? 1.03 : 0.98)
                        .animation(Animation.easeInOut(duration: 2.2).repeatForever(autoreverses: true), value: logoPulse)
                    
                    Text("GodDataX iOS")
                        .font(.rajdhani(32, weight: .bold))
                        .foregroundColor(.white)
                        .kerning(1.6)
                }
                        .font(.rajdhani(32, weight: .bold))
                        .foregroundColor(.white)
                        .kerning(1.6)
                }
                .onAppear {
                    logoPulse = true
                }
                
                Spacer(minLength: 30)
                
                // 3. Lower Form Section (Welcome Back + Charcoal Capsule + Red Pill Button)
                VStack(spacing: 18) {
                    // Welcome Back Headline
                    VStack(spacing: 4) {
                        Text("Welcome Back")
                            .font(.rajdhani(25, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .center)
                        
                        Text("Sign in to continue")
                            .font(.rajdhani(13, weight: .medium))
                            .foregroundColor(Color.gray.opacity(0.85))
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .padding(.bottom, 4)
                    
                    // Dark Charcoal Rounded Input Capsule
                    HStack(spacing: 12) {
                        Image(systemName: "key.fill")
                            .foregroundColor(Color.gray.opacity(0.8))
                            .font(.system(size: 15))
                        
                        TextField("Masukkan Lisensi", text: $inputKey)
                            .font(.rajdhani(16, weight: .semibold))
                            .foregroundColor(.white)
                            .autocapitalization(.allCharacters)
                            .disableAutocorrection(true)
                        
                        if !inputKey.isEmpty {
                            Button(action: { inputKey = "" }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(Color.gray.opacity(0.7))
                                    .font(.system(size: 16))
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .frame(height: 54)
                    .background(Color(hex: "22242D"))
                    .cornerRadius(27)
                    .overlay(
                        RoundedRectangle(cornerRadius: 27)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    
                    // Error Notice Container (Hanya tampil jika ada error)
                    if let error = authService.errorMessage {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.circle.fill")
                                .font(.system(size: 12))
                            Text(error)
                                .font(.rajdhani(13, weight: .semibold))
                        }
                        .foregroundColor(Color(hex: "FF453A"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color(hex: "FF453A").opacity(0.12))
                        .cornerRadius(20)
                        .transition(.opacity)
                    }
                    
                    // Vibrant Red Pill Button "LOGIN"
                    Button(action: handleLogin) {
                        HStack {
                            if authService.isVerifying {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("LOGIN")
                                    .font(.rajdhani(17, weight: .bold))
                                    .kerning(1.5)
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color(hex: "E50914"))
                        .cornerRadius(26)
                        .shadow(color: Color(hex: "E50914").opacity(0.4), radius: 10, y: 4)
                    }
                    .disabled(authService.isVerifying)
                    
                    Text("GodDataX Private Access")
                        .font(.rajdhani(12, weight: .medium))
                        .foregroundColor(Color.gray.opacity(0.5))
                        .padding(.top, 4)
                }
                .padding(.horizontal, 28)
                
                Spacer(minLength: 40)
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
            } else {
                let successGen = UINotificationFeedbackGenerator()
                successGen.notificationOccurred(.success)
            }
        }
    }
}
