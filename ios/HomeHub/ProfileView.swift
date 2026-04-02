import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState

    private var user: User { appState.currentUser! }
    private var isParent: Bool { user.role == .parent }

    // Parent stats
    private var totalTasks: Int { appState.tasks.count }
    private var completedTasks: Int { appState.tasks.filter { $0.status == .done }.count }
    private var pendingReview: Int { appState.tasks.filter { $0.status == .inProgress }.count }

    // Child stats
    private var childTasksDone: Int {
        appState.tasks.filter { $0.assignedTo == user.id && $0.status == .done }.count
    }
    private var badgesEarned: Int {
        user.badges?.filter { $0.unlocked }.count ?? 0
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 24) {

                // MARK: Header
                header

                // MARK: Profile Card
                profileCard

                if isParent {
                    parentSections
                } else {
                    childSections
                }

                Color.clear.frame(height: 80)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Profile")
                .font(.title2.weight(.bold))
            Spacer()
            Button {
                appState.logout()
            } label: {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.subheadline)
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(.background)
                            .shadow(color: .black.opacity(0.05), radius: 4)
                    )
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Profile Card

    private var profileCard: some View {
        VStack(spacing: 8) {
            Text(user.avatar)
                .font(.system(size: 52))
                .frame(width: 88, height: 88)
                .background(
                    Circle()
                        .fill(.background)
                        .strokeBorder(Color.indigo.opacity(0.15), lineWidth: 4)
                        .shadow(color: .black.opacity(0.06), radius: 8)
                )

            Text(user.name)
                .font(.title2.weight(.bold))

            Text(isParent ? "Parent Account" : "Level \(user.level ?? 1) Helper")
                .font(.caption.weight(.semibold))
                .textCase(.uppercase)
                .tracking(1)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Parent Sections

    private var parentSections: some View {
        VStack(spacing: 20) {

            // Family Members
            VStack(alignment: .leading, spacing: 12) {
                Text("Family Members")
                    .font(.headline)

                VStack(spacing: 8) {
                    ForEach(appState.users.filter { $0.role == .child }) { child in
                        HStack(spacing: 12) {
                            Text(child.avatar)
                                .font(.title3)
                                .frame(width: 44, height: 44)
                                .background(
                                    Circle().fill(Color(.systemGray6))
                                )
                            VStack(alignment: .leading, spacing: 2) {
                                Text(child.name)
                                    .font(.subheadline.weight(.bold))
                                Text("Level \(child.level ?? 1) Helper")
                                    .font(.caption2.weight(.medium))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(.background)
                        )
                    }
                }
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(.background)
                        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
                )
            }

            // Task Overview
            VStack(alignment: .leading, spacing: 12) {
                Text("Task Overview")
                    .font(.headline)

                VStack(spacing: 12) {
                    statRow("Assigned Tasks",  value: "\(totalTasks)",     color: .primary)
                    statRow("Completed Today", value: "\(completedTasks)", color: .green)
                    statRow("Pending Review",  value: "\(pendingReview)",  color: .orange)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(.background)
                        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
                )
            }

            // Quick Settings
            VStack(alignment: .leading, spacing: 12) {
                Text("Quick Settings")
                    .font(.headline)

                VStack(spacing: 4) {
                    settingsRow(icon: "bell.fill", label: "Notifications")
                    settingsRow(icon: "shield.fill", label: "Privacy")
                }
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(.background)
                        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
                )
            }
        }
    }

    // MARK: - Child Sections

    private var childSections: some View {
        VStack(spacing: 20) {

            // Stats Grid
            HStack(spacing: 12) {
                childStatCard(label: "Points",     value: "\(user.points)",    color: .orange)
                childStatCard(label: "Tasks Done", value: "\(childTasksDone)", color: .green)
                childStatCard(label: "Badges",     value: "\(badgesEarned)",   color: .indigo)
            }

            // My Badges
            VStack(alignment: .leading, spacing: 12) {
                Text("My Badges")
                    .font(.headline)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(user.badges ?? []) { badge in
                            VStack(spacing: 8) {
                                Text(badge.icon)
                                    .font(.system(size: 32))
                                    .frame(width: 64, height: 64)
                                    .background(
                                        Circle()
                                            .fill(badge.unlocked ? Color.indigo.opacity(0.12) : Color(.systemGray6))
                                            .strokeBorder(badge.unlocked ? Color.indigo.opacity(0.3) : .clear, lineWidth: 2)
                                    )
                                    .grayscale(badge.unlocked ? 0 : 1)
                                    .opacity(badge.unlocked ? 1 : 0.5)

                                Text(badge.unlocked ? badge.name : "Locked")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(badge.unlocked ? .primary : .secondary)
                            }
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(.background)
                        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
                )
            }

            // Rewards Shop
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Rewards Shop")
                        .font(.headline)
                    Spacer()
                    Text("\(user.points) pts")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.orange)
                }

                VStack(spacing: 8) {
                    ForEach(appState.rewards) { reward in
                        let canAfford = user.points >= reward.cost
                        HStack(spacing: 12) {
                            Text(reward.icon)
                                .font(.title2)
                                .frame(width: 48, height: 48)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color(.systemGray6))
                                )

                            VStack(alignment: .leading, spacing: 2) {
                                Text(reward.title)
                                    .font(.subheadline.weight(.bold))
                                Text("\(reward.cost) points")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(.orange)
                            }

                            Spacer()

                            Button {
                                appState.redeemReward(rewardId: reward.id)
                            } label: {
                                Text(canAfford ? "Redeem" : "Not enough")
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .fill(canAfford ? Color.primary : Color(.systemGray5))
                                    )
                                    .foregroundStyle(canAfford ? Color(.systemBackground) : .secondary)
                            }
                            .disabled(!canAfford)
                            .buttonStyle(ScaleButtonStyle())
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(.background)
                        )
                    }
                }
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(.background)
                        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
                )
            }
        }
    }

    // MARK: - Helpers

    private func statRow(_ label: String, value: String, color: Color) -> some View {
        HStack {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.title3.weight(.black))
                .foregroundStyle(color)
        }
    }

    private func settingsRow(icon: String, label: String) -> some View {
        Button { } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.subheadline)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color(.systemGray6)))
                    .foregroundStyle(.secondary)
                Text(label)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.background)
            )
        }
        .buttonStyle(.plain)
    }

    private func childStatCard(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.title2.weight(.black))
                .foregroundStyle(color)
            Text(label.uppercased())
                .font(.system(size: 8, weight: .bold))
                .tracking(0.5)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.background)
                .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
        )
    }
}
