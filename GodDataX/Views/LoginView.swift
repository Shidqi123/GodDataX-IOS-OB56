import SwiftUI

struct LoginView: View {
    @ObservedObject var authService = AuthService.shared
    @State private var inputKey: String = ""
    
    var body: some View {
        ZStack {
            // Slate Grey Theme Background (#32353C)
            Color(hex: "32353C")
                .ignoresSafeArea()
            
            VStack(spacing: 26) {
                Spacer()
                
                // Top Squircle GDX App Icon & Brand Title (zero round circles, zero endless pulse loop)
                VStack(spacing: 14) {
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 96, height: 96)
                        .padding(8)
                        .background(Color.black)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(Color.white.opacity(0.22), lineWidth: 1.5)
                        )
                        .shadow(color: Color.black.opacity(0.32), radius: 14, y: 6)
                    
                    Text("GodDataX iOS")
                        .font(.rajdhani(32, weight: .bold))
                        .foregroundColor(.white)
                }
                
                GlassCard(borderColor: Color.white.opacity(0.14), cornerRadius: 20) {
                    VStack(spacing: 16) {
                        HStack(spacing: 12) {
                            Image(systemName: "key.fill")
                                .foregroundColor(Color(hex: "FF2934"))
                                .font(.system(size: 15, weight: .bold))
                            
                            SecureField("Masukkan Kunci Lisensi", text: $inputKey)
                                .font(.rajdhani(16, weight: .semibold))
                                .foregroundColor(.white)
                                .autocapitalization(.allCharacters)
                                .disableAutocorrection(true)
                            
                            if !inputKey.isEmpty {
                                Button(action: { inputKey = "" }) {
                                    Text("Hapus")
                                        .font(.system(size: 11.5, weight: .semibold))
                                        .foregroundColor(Color(hex: "D1D5DB"))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(
                                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                                .fill(Color(hex: "24272D"))
                                        )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(14)
                        .background(Color(hex: "1A1C21"))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.white.opacity(0.12), lineWidth: 1)
                        )
                        
                        if let error = authService.errorMessage {
                            Text(error)
                                .font(.system(size: 12.5, weight: .medium))
                                .foregroundColor(Color(hex: "FCA5A5"))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 4)
                                .transition(.opacity)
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
                            .shadow(color: Color(hex: "D91B24").opacity(0.38), radius: 10, y: 4)
                        }
                        .disabled(authService.isVerifying)
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
                Spacer()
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
