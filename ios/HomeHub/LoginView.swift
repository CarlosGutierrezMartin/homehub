import SwiftUI

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedRole: Role = .parent
    @Namespace private var tabAnimation

    private var filteredUsers: [User] {
        appState.users.filter { $0.role == selectedRole }
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Card
                VStack(spacing: 24) {

                    // Logo
                    VStack(spacing: 4) {
                        HStack(spacing: 8) {
                            Image(systemName: "house.fill")
                                .font(.system(size: 28, weight: .bold))
                            VStack(alignment: .leading, spacing: -4) {
                                Text("home")
                                    .font(.system(size: 32, weight: .black))
                                Text("hub")
                                    .font(.system(size: 32, weight: .black))
                            }
                        }
                        .foregroundStyle(.primary)

                        Text("Manage your home, together.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // Role Toggle
                    HStack(spacing: 0) {
                        roleButton(.parent, label: "Parent Login")
                        roleButton(.child, label: "Child Login")
                    }
                    .padding(4)
                    .background(
                        RoundedRectangle(cornerRadius: 30, style: .continuous)
                            .fill(Color(.systemGray6))
                    )

                    // Users Grid
                    VStack(spacing: 16) {
                        Text("Select a demo user to continue")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            ForEach(filteredUsers) { user in
                                Button {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        appState.login(userId: user.id)
                                    }
                                } label: {
                                    VStack(spacing: 8) {
                                        Text(user.avatar)
                                            .font(.system(size: 40))
                                        Text(user.name)
                                            .font(.headline)
                                            .foregroundStyle(.primary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 20)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .strokeBorder(Color(.systemGray4), lineWidth: 2)
                                    )
                                }
                                .buttonStyle(ScaleButtonStyle())
                            }
                        }
                    }

                    // Create Account
                    VStack(spacing: 12) {
                        Divider()
                        Text("Don't have an account?")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Button {
                            // Placeholder
                        } label: {
                            Text("Create Family Account")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                                        .strokeBorder(Color(.systemGray4), lineWidth: 2)
                                )
                        }
                        .foregroundStyle(.primary)
                    }
                }
                .padding(28)
                .background(
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .fill(.background)
                        .shadow(color: .black.opacity(0.06), radius: 20, y: 8)
                )
                .padding(.horizontal, 16)

                Spacer()
            }
        }
    }

    // MARK: - Role Toggle Button

    @ViewBuilder
    private func roleButton(_ role: Role, label: String) -> some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                selectedRole = role
            }
        } label: {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    Group {
                        if selectedRole == role {
                            Capsule()
                                .fill(.primary)
                                .matchedGeometryEffect(id: "roleTab", in: tabAnimation)
                        }
                    }
                )
                .foregroundStyle(selectedRole == role ? Color(.systemBackground) : .secondary)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Scale Button Style (for tap feedback)

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
