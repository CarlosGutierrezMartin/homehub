import SwiftUI

struct TaskRowView: View {
    let task: HomeTask
    let assignedUser: User?
    let role: Role
    var onComplete: ((String) -> Void)?
    var onDelete: ((String) -> Void)?

    private var isDone: Bool { task.status == .done }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // Top row: checkbox + title + action
            HStack(alignment: .top, spacing: 12) {
                // Checkbox
                Button {
                    if !isDone { onComplete?(task.id) }
                } label: {
                    Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundStyle(isDone ? .green : Color(.systemGray3))
                }
                .disabled(isDone || role == .parent)
                .buttonStyle(.plain)

                // Title + due date
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.subheadline.weight(.semibold))
                        .strikethrough(isDone)
                        .foregroundStyle(isDone ? .secondary : .primary)

                    Label {
                        Text("Due: \(task.dueDate, format: .dateTime.month(.abbreviated).day().year())")
                            .font(.caption2)
                    } icon: {
                        Image(systemName: "clock")
                            .font(.caption2)
                    }
                    .foregroundStyle(.secondary)
                }

                Spacer()

                // Right action
                if role == .parent {
                    Button {
                        onDelete?(task.id)
                    } label: {
                        Image(systemName: "trash")
                            .font(.subheadline)
                            .foregroundStyle(Color(.systemGray3))
                    }
                    .buttonStyle(.plain)
                } else {
                    pointsBadge
                }
            }

            // Bottom row: tags + action
            HStack {
                // Tags
                HStack(spacing: 6) {
                    tagPill(task.tag, color: .secondary)
                    priorityPill
                }

                Spacer()

                if role == .parent {
                    HStack(spacing: 8) {
                        if let user = assignedUser {
                            HStack(spacing: 4) {
                                Text(user.avatar)
                                    .font(.caption)
                                Text(user.name)
                                    .font(.caption2.weight(.medium))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(Color(.systemGray6))
                            )
                        } else {
                            Label("Assign", systemImage: "person.badge.plus")
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(.indigo)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(Color.indigo.opacity(0.1))
                                )
                        }
                        pointsBadge
                    }
                } else {
                    Button {
                        if !isDone { onComplete?(task.id) }
                    } label: {
                        Text(isDone ? "Completed" : "Start Task")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(isDone ? Color(.systemGray5) : .primary)
                            )
                            .foregroundStyle(isDone ? .secondary : Color(.systemBackground))
                    }
                    .disabled(isDone)
                    .buttonStyle(ScaleButtonStyle())
                }
            }
            .padding(.leading, 36) // align with title (past checkbox)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.background)
                .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
        )
        .opacity(isDone ? 0.6 : 1)
    }

    // MARK: - Sub-views

    private var pointsBadge: some View {
        HStack(spacing: 2) {
            Text("★")
            Text("\(task.points) pts")
                .font(.caption2.weight(.bold))
        }
        .foregroundStyle(.orange)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(Color.orange.opacity(0.12))
        )
    }

    private var priorityPill: some View {
        let (color, _): (Color, String) = {
            switch task.priority {
            case .high:   return (.red, "High")
            case .medium: return (.orange, "Medium")
            case .low:    return (.green, "Low")
            }
        }()
        return tagPill(task.priority.rawValue, color: color)
    }

    private func tagPill(_ text: String, color: Color) -> some View {
        Text(text.uppercased())
            .font(.system(size: 9, weight: .bold))
            .tracking(0.5)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(color.opacity(0.1))
            )
            .foregroundStyle(color)
    }
}
