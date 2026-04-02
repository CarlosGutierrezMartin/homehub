import SwiftUI

struct TasksView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedDate: Date = .now

    private var user: User { appState.currentUser! }
    private var isParent: Bool { user.role == .parent }

    private var displayTasks: [HomeTask] {
        isParent
            ? appState.tasks
            : appState.tasks.filter { $0.assignedTo == user.id }
    }

    /// 5-day strip starting from today
    private var weekDates: [Date] {
        (0..<5).compactMap { offset in
            Calendar.current.date(byAdding: .day, value: offset, to: Calendar.current.startOfDay(for: .now))
        }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {

                // MARK: Header
                header

                // MARK: Date Strip
                dateStrip

                // MARK: Task List
                taskList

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
            Text(isParent ? "Tasks Management" : "My Tasks")
                .font(.title2.weight(.bold))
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

    // MARK: - Date Strip

    private var dateStrip: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(Date.now, format: .dateTime.weekday(.wide).month(.wide).day().year())
                    .font(.subheadline.weight(.semibold))
                Spacer()
                if isParent {
                    Button {
                        appState.isAddingTask = true
                    } label: {
                        Label("Create Task", systemImage: "plus")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(.primary))
                            .foregroundStyle(Color(.systemBackground))
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
            }

            HStack(spacing: 8) {
                ForEach(weekDates, id: \.self) { date in
                    let isSelected = Calendar.current.isDate(date, inSameDayAs: selectedDate)
                    let isToday = Calendar.current.isDateInToday(date)

                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedDate = date
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Text(isToday ? "Today" : date.formatted(.dateTime.weekday(.abbreviated)))
                                .font(.system(size: 9, weight: .bold))
                                .textCase(.uppercase)
                                .tracking(0.5)
                                .foregroundStyle(isSelected ? .white.opacity(0.6) : .secondary)

                            Text("\(Calendar.current.component(.day, from: date))")
                                .font(.title3.weight(.black))
                                .foregroundStyle(isSelected ? .white : .primary)

                            Text(date.formatted(.dateTime.month(.abbreviated)))
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(isSelected ? .white.opacity(0.6) : .secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(isSelected ? Color.primary : .background)
                                .shadow(color: isSelected ? .black.opacity(0.15) : .black.opacity(0.03), radius: isSelected ? 8 : 3, y: 2)
                        )
                        .scaleEffect(isSelected ? 1.05 : 1.0)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Task List

    private var taskList: some View {
        VStack(spacing: 12) {
            ForEach(displayTasks) { task in
                TaskRowView(
                    task: task,
                    assignedUser: appState.users.first { $0.id == task.assignedTo },
                    role: user.role,
                    onComplete: { appState.completeTask(taskId: $0) },
                    onDelete: { appState.deleteTask(taskId: $0) }
                )
            }

            if displayTasks.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.green.opacity(0.4))
                    Text("No tasks yet!")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            }
        }
    }
}
