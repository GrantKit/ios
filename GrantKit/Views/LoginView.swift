import SwiftUI

struct LoginView: View {
    @ObservedObject var viewModel: AuthViewModel

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 24) {
                // Logo
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.primary100)
                        .frame(width: 64, height: 64)

                    Text("G")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(Color.primary600)
                }

                // Title
                VStack(spacing: 8) {
                    Text("Welcome to GrantKit")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.secondary900)

                    Text("Sign in to manage your grant applications.")
                        .font(.body)
                        .foregroundColor(Color.secondary500)
                        .multilineTextAlignment(.center)
                }

                // Error message
                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.error.opacity(0.9))
                        .cornerRadius(12)
                }

                // Sign in button
                Button {
                    Task {
                        await viewModel.signInWithGoogle()
                    }
                } label: {
                    HStack(spacing: 12) {
                        if viewModel.isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Image(systemName: "globe")
                                .font(.system(size: 18))
                        }
                        Text("Sign in with Google")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(AppButtonStyle())
                .disabled(viewModel.isLoading)

                // Learn more link
                Link("Learn more at grantkit.io", destination: URL(string: "https://grantkit.io")!)
                    .font(.caption)
                    .foregroundColor(Color.primary600)
            }
            .padding(32)
            .background(Color.white)
            .cornerRadius(24)
            .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: 10)
            .padding(.horizontal, 24)

            Spacer()
        }
        .background(Color.secondary50)
    }
}

#Preview {
    LoginView(viewModel: AuthViewModel())
}
