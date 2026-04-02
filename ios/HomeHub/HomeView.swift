import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appState: AppState

    private var user: User { appState.currentUser! }
    private var isParent: Bool { user.role == .parent }

    private var displayTasks: [HomeTask] {
        isParent
            ? appState.tasks
            : appState.tasks.filter { $0.assignedTo == user.id }
    }

    private var totalCount: Int { displayTasks.count }
    private var doneCount: Int { displayTasks.filter { $0.status == .done }.count }
    private var inProgressCount: Int { displayTasks.filter { $0.status == .inProgress }.count }
    private var pendingCount: Int { displayTasks.filter { $0.status == .pending }.count }

    private var topUsers: [User] {
        appState.users.sorted { $0.points > $1.points }.prefix(3).map { $0 }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {

                // MARK: Header
                header

                // MARK: Task Summary
                taskSummarySection

                // MARK: Recent Tasks
                recentTasksSection

                // MARK: Mini Leaderboard
                miniLeaderboard

                // Bottom spacer for tab bar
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
            VStack(alignment: .leading, spacing: 2) {
                Text("Hello, \(user.name)! 👋")
                    .font(.title2.weight(.bold))
                Text("Let's get things done today.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(user.avatar)
                .font(.system(size: 28))
                .frame(width: 48, height: 48)
                .background(
                    Circle()
                        .fill(.background)
                        .shadow(color: .black.opacity(0.05), radius: 4)
                )
        }
    }

    // MARK: - Task Summary

    private var taskSummarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Task Summary")
                    .font(.headline)
                Spacer()
                if isParent {
                    Button {
                        appState.isAddingTask = true
                    } label: {
                        Label("Add Task", systemImage: "plus")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(.primary))
                            .foregroundStyle(Color(.systemBackground))
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                StatBlock(label: "Total",       count: totalCount,      color: Color(.systemGray5), textColor: .primary)
                StatBlock(label: "Done",        count: doneCount,       color: .green.opacity(0.15), textColor: .green)
                StatBlock(label: "In Progress", count: inProgressCount, color: .blue.opacity(0.15),  textColor: .blue)
                StatBlock(label: "Pending",     count: pendingCount,    color: .orange.opacity(0.15), textColor: .orange)
            }
        }
    }

    // MARK: - Recent Tasks List

    private var recentTasksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tasks")
                .font(.headline)

            ForEach(displayTasks.prefix(3)) { task in
                TaskRowView(
                    task: task,
                    assignedUser: appState.users.first { $0.id == task.assignedTo },
                    role: user.role,
                    onComplete: { appState.completeTask(taskId: $0) },
                    onDelete: { appState.deleteTask(taskId: $0) }
                )
            }
        }
    }

    // MARK: - Mini Leaderboard

    private var miniLeaderboard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Leaderboard")
                .font(.headline)

            VStack(spacing: 0) {
                ForEach(Array(topUsers.enumerated()), id: \.element.id) { index, leaderUser in
                    HStack(spacing: 12) {
                        Text("\(index + 1)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.secondary)
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(Color(.systemGray6)))

                        Text(leaderUser.avatar)
                            .font(.title3)
                            .frame(width: 40, height: 40)
                            .background(
                                Circle()
                                    .fill(Color(.systemGray6))
                            )

                        Text(leaderUser.name)
                            .font(.subheadline.weight(.semibold))

                        Spacer()

                        HStack(spacing: 4) {
                            Text("\(leaderUser.points)")
                                .font(.subheadline.weight(.bold))
                            Text("★")
                                .foregroundStyle(.orange)
                        }
                    }
                    .padding(.vertical, 10)
                    if index < topUsers.count - 1 {
                        Divider()
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(.background)
                    .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
            )
        }
    }
}

// MARK: - Stat Block

struct StatBlock: View {
    let label: String
    let count: Int
    let color: Color
    let textColor: Color

    var body: some View {
        VStack(spacing: 4) {
            Text("\(count)")
                .font(.title2.weight(.black))
                .foregroundStyle(textColor)
            Text(label.uppercased())
                .font(.system(size: 8, weight: .bold))
                .tracking(0.5)
                .foregroundStyle(textColor.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(color)
        )
    }
}
