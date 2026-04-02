import SwiftUI

struct LeaderboardView: View {
    @EnvironmentObject var appState: AppState

    private var user: User { appState.currentUser! }

    private var sortedUsers: [User] {
        appState.users.sorted { $0.points > $1.points }
    }

    private var top3: [User] { Array(sortedUsers.prefix(3)) }

    /// Podium order: 2nd, 1st, 3rd
    private var podiumUsers: [(user: User?, rank: Int)] {
        [
            (top3.count > 1 ? top3[1] : nil, 2),
            (top3.count > 0 ? top3[0] : nil, 1),
            (top3.count > 2 ? top3[2] : nil, 3),
        ]
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {

                // MARK: Header
                header

                // MARK: Podium
                podiumSection

                // MARK: Full Rankings
                fullRankings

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
            HStack(spacing: 8) {
                Image(systemName: "trophy.fill")
                    .font(.title3)
                Text("Leaderboard")
                    .font(.title2.weight(.bold))
            }
            Spacer()
            Text(user.avatar)
                .font(.title3)
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(.background)
                        .shadow(color: .black.opacity(0.05), radius: 4)
                )
        }
    }

    // MARK: - Podium

    private var podiumSection: some View {
        HStack(alignment: .bottom, spacing: 12) {
            ForEach(podiumUsers, id: \.rank) { item in
                if let podiumUser = item.user {
                    podiumColumn(user: podiumUser, rank: item.rank)
                } else {
                    Spacer().frame(width: 80)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40) // room for avatars above columns
    }

    private func podiumColumn(user: User, rank: Int) -> some View {
        let columnHeight: CGFloat = rank == 1 ? 120 : rank == 2 ? 90 : 70
        let borderColor: Color = rank == 1 ? .yellow : rank == 2 ? .gray : .orange
        let gradient: [Color] = rank == 1
            ? [.yellow.opacity(0.25), .yellow.opacity(0.08)]
            : rank == 2
                ? [Color(.systemGray4).opacity(0.5), Color(.systemGray5).opacity(0.3)]
                : [.orange.opacity(0.25), .orange.opacity(0.08)]

        return VStack(spacing: 0) {
            // Avatar
            ZStack(alignment: .bottom) {
                Text(user.avatar)
                    .font(.system(size: 32))
                    .frame(width: 52, height: 52)
                    .background(
                        Circle()
                            .fill(.background)
                            .strokeBorder(borderColor, lineWidth: 3)
                            .shadow(color: borderColor.opacity(0.3), radius: 6)
                    )

                // Rank badge
                Text("\(rank)")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 22)
                    .background(
                        Circle()
                            .fill(borderColor)
                            .strokeBorder(.background, lineWidth: 2)
                    )
                    .offset(y: 10)
            }
            .padding(.bottom, 16)

            // Column
            VStack(spacing: 4) {
                Spacer()
                Text(user.name)
                    .font(.caption.weight(.bold))
                Text("\(user.points) pts")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: columnHeight)
            .background(
                UnevenRoundedRectangle(topLeadingRadius: 16, topTrailingRadius: 16)
                    .fill(
                        LinearGradient(colors: gradient, startPoint: .top, endPoint: .bottom)
                    )
            )
        }
    }

    // MARK: - Full Rankings

    private var fullRankings: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Full Rankings")
                .font(.headline)

            VStack(spacing: 8) {
                ForEach(Array(sortedUsers.enumerated()), id: \.element.id) { index, rankedUser in
                    let isCurrentUser = rankedUser.id == user.id
                    HStack(spacing: 12) {
                        // Rank number
                        Text("\(index + 1)")
                            .font(.caption.weight(.bold))
                            .frame(width: 28, height: 28)
                            .background(
                                Circle()
                                    .fill(rankColor(index))
                            )
                            .foregroundStyle(index < 3 ? .white : .secondary)

                        // Avatar
                        Text(rankedUser.avatar)
                            .font(.title3)
                            .frame(width: 40, height: 40)
                            .background(
                                Circle()
                                    .fill(.background)
                                    .shadow(color: .black.opacity(0.04), radius: 2)
                            )

                        // Name + streak
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(rankedUser.name)
                                    .font(.subheadline.weight(.bold))
                                if isCurrentUser {
                                    Text("YOU")
                                        .font(.system(size: 8, weight: .bold))
                                        .tracking(1)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(
                                            Capsule()
                                                .fill(Color.indigo.opacity(0.12))
                                        )
                                        .foregroundStyle(.indigo)
                                }
                            }
                            Text("🔥 \(rankedUser.streak ?? 0) day streak")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        // Points
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(rankedUser.points)")
                                .font(.headline.weight(.black))
                            HStack(spacing: 2) {
                                Text("★")
                                    .foregroundStyle(.orange)
                                Text("This week")
                                    .foregroundStyle(.secondary)
                            }
                            .font(.system(size: 9, weight: .semibold))
                        }
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(isCurrentUser ? Color.indigo.opacity(0.06) : .background)
                            .strokeBorder(isCurrentUser ? Color.indigo.opacity(0.2) : .clear, lineWidth: 1)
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

    private func rankColor(_ index: Int) -> Color {
        switch index {
        case 0:  return .yellow
        case 1:  return .gray
        case 2:  return .orange
        default: return Color(.systemGray5)
        }
    }
}
