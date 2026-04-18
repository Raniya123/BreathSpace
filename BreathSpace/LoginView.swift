import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @AppStorage("isGuestUser") private var isGuestUser = false
    @AppStorage("userName") private var userName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var isBreathing = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Spacer()

                VStack(spacing: 14) {
                    ZStack {
                        ring(80, .teal.opacity(0.2), delay: 0.6)
                        ring(62, .teal.opacity(0.4), delay: 0.3)
                        ring(46, .teal.opacity(0.8), delay: 0)
                    }
                    .frame(width: 90, height: 90)

                    Text("BreathSpace")
                        .font(.title2.weight(.semibold))
                        .fontDesign(.rounded)
                        .foregroundStyle(.teal)
                }

                Spacer(minLength: 32)

                VStack(spacing: 16) {
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .textFieldStyle(.roundedBorder)

                    SecureField("Password", text: $password)
                        .textFieldStyle(.roundedBorder)

                    Button("Sign in") {
                        isGuestUser = false
                        userName = email.isEmpty ? "Member" : email.components(separatedBy: "@").first ?? "Member"
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonStyle(PressableButtonStyle())
                    .tint(.teal)
                    .controlSize(.large)
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 24)

                HStack {
                    Rectangle().fill(Color.secondary.opacity(0.3)).frame(height: 1)
                    Text("or").foregroundStyle(.secondary).font(.callout).fontDesign(.rounded)
                    Rectangle().fill(Color.secondary.opacity(0.3)).frame(height: 1)
                }
                .padding(.horizontal, 24)

                VStack(spacing: 12) {
                    SignInWithAppleButton(.signIn) { _ in
                    } onCompletion: { _ in
                        isGuestUser = false
                        userName = "Apple User"
                    }
                    .signInWithAppleButtonStyle(.black)
                    .frame(height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    Button {
                        isGuestUser = false
                        userName = "Google User"
                    } label: {
                        Label("Continue with Google", systemImage: "g.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .buttonStyle(PressableButtonStyle())
                    .tint(.teal)
                    .controlSize(.large)
                }
                .padding(.horizontal, 24)

                Spacer(minLength: 6)

                Button("Continue as guest ->") {
                    userName = "Guest"
                    isGuestUser = true
                }
                .font(.callout.weight(.semibold))
                .fontDesign(.rounded)
                .foregroundStyle(.teal)
                .padding(.bottom, 16)
            }
            .background(Color(.systemBackground))
            .navigationBarHidden(true)
            .onAppear {
                withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                    isBreathing = true
                }
            }
        }
    }

    private func ring(_ size: CGFloat, _ color: Color, delay: Double) -> some View {
        Circle()
            .stroke(color, lineWidth: 2.5)
            .frame(width: size, height: size)
            .scaleEffect(isBreathing ? 1.08 : 0.92)
            .animation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true).delay(delay), value: isBreathing)
    }
}
