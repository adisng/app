import SwiftUI

struct LoginView: View {
    @ObservedObject var auth: AuthService
    @StateObject private var biometric = BiometricAuthService()
    @State private var selectedUser: CoupleUser?
    @State private var pin = ""

    var body: some View {
        ZStack {
            LRTheme.canvas.ignoresSafeArea()

            VStack(spacing: 32) {
                // Brand header
                HStack(spacing: 10) {
                    Image("AppLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 34, height: 34)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    Text("2102")
                        .font(.system(size: 28, weight: .black))
                        .tracking(2)
                        .foregroundStyle(LRTheme.accent)
                }
                .padding(.top, 24)

                Spacer()

                if let user = selectedUser {
                    // Selected user unlock sheet
                    VStack(spacing: 20) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 18)
                                .fill(user == .aaditya ? LRTheme.accentDim : Color.pink.opacity(0.18))
                                .frame(width: 112, height: 112)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18)
                                        .stroke(user == .aaditya ? LRTheme.accent : .pink, lineWidth: 2.5)
                                )
                            Text(user.avatarEmoji)
                                .font(.system(size: 52))
                        }

                        Text(user.displayName)
                            .font(.system(size: 26, weight: .black))
                            .foregroundStyle(.white)

                        SecureField("Enter 4-digit PIN (default \(user.defaultPIN))", text: $pin)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.center)
                            .padding()
                            .frame(maxWidth: 280)
                            .lrCard()
                            .foregroundStyle(.white)

                        if let error = auth.errorMessage {
                            Text(error)
                                .font(.caption.bold())
                                .foregroundStyle(LRTheme.danger)
                        }

                        VStack(spacing: 10) {
                            Button("Enter") {
                                _ = auth.loginWithPIN(user: user, pin: pin)
                            }
                            .buttonStyle(LRPrimaryButtonStyle())

                            Button {
                                Task {
                                    _ = await auth.loginWithBiometrics(user: user, biometric: biometric)
                                }
                            } label: {
                                Label("Use \(biometric.biometricTypeName)", systemImage: "faceid")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .lrCard()
                            }

                            Button("Switch Profile") {
                                withAnimation(.easeOut(duration: 0.2)) {
                                    selectedUser = nil
                                    pin = ""
                                    auth.errorMessage = nil
                                }
                                LRHaptics.impact(.light)
                            }
                            .font(.caption.bold())
                            .foregroundStyle(LRTheme.textSecond)
                            .padding(.top, 6)
                        }
                        .frame(maxWidth: 280)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                } else {
                    // Netflix-style "Who's leveling up?" picker
                    VStack(spacing: 28) {
                        Text("Who's leveling up?")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundStyle(.white)

                        HStack(spacing: 24) {
                            ForEach(CoupleUser.allCases) { user in
                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
                                        selectedUser = user
                                        pin = ""
                                        auth.errorMessage = nil
                                    }
                                    LRHaptics.impact(.medium)
                                } label: {
                                    VStack(spacing: 12) {
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 16)
                                                .fill(user == .aaditya ? LRTheme.accentDim : Color.pink.opacity(0.18))
                                                .frame(width: 124, height: 124)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 16)
                                                        .stroke(user == .aaditya ? LRTheme.accent : .pink.opacity(0.8), lineWidth: 2)
                                                )
                                            Text(user.avatarEmoji)
                                                .font(.system(size: 56))
                                        }
                                        Text(user.displayName)
                                            .font(.headline)
                                            .foregroundStyle(.white.opacity(0.85))
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }

                Spacer()
                Spacer()
            }
            .padding(LRTheme.screenPadding)
        }
        .preferredColorScheme(.dark)
    }
}
