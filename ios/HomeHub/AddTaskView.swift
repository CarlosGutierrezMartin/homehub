import SwiftUI

struct AddTaskView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var draft = TaskDraft()

    private var children: [User] {
        appState.users.filter { $0.role == .child }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    // MARK: Title
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Task Title")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                        TextField("e.g., Clean your room", text: $draft.title)
                            .textFieldStyle(.plain)
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color(.systemGray6))
                            )
                    }

                    // MARK: Category & Priority
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Category")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                            Picker("Category", selection: $draft.tag) {
                                ForEach(TaskTag.allCases, id: \.self) { tag in
                                    Text(tag.rawValue).tag(tag.rawValue)
                                }
                            }
                            .pickerStyle(.menu)
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color(.systemGray6))
                            )
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Priority")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                            Picker("Priority", selection: $draft.priority) {
                                ForEach(TaskPriority.allCases, id: \.self) { p in
                                    Text(p.rawValue).tag(p)
                                }
                            }
                            .pickerStyle(.menu)
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color(.systemGray6))
                            )
                        }
                    }

                    // MARK: Points & Due Date
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Points")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)

                            Stepper("\(draft.points)", value: $draft.points, in: 5...100, step: 5)
                                .padding(10)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color(.systemGray6))
                                )
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Due Date")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                            DatePicker("", selection: $draft.dueDate, displayedComponents: .date)
                                .labelsHidden()
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color(.systemGray6))
                                )
                        }
                    }

                    // MARK: Assign To
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Assign To (Optional)")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                assignButton(id: nil, label: "Anyone", avatar: nil)
                                ForEach(children) { child in
                                    assignButton(id: child.id, label: child.name, avatar: child.avatar)
                                }
                            }
                        }
                    }

                    // MARK: Submit
                    Button {
                        guard !draft.title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        appState.addTask(draft)
                        dismiss()
                    } label: {
                        Text("Create Task")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color.indigo)
                                    .shadow(color: .indigo.opacity(0.3), radius: 8, y: 4)
                            )
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .padding(.top, 8)
                }
                .padding(20)
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .primaryAction) {
                    Button {
                        // AI Suggest placeholder — can be wired to an API later
                    } label: {
                        Label("AI Suggest", systemImage: "sparkles")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.indigo)
                    }
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Assign Button

    private func assignButton(id: String?, label: String, avatar: String?) -> some View {
        let isSelected = draft.assignedTo == id

        return Button {
            draft.assignedTo = id
        } label: {
            HStack(spacing: 6) {
                if let avatar {
                    Text(avatar)
                        .font(.subheadline)
                }
                Text(label)
                    .font(.subheadline.weight(.medium))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isSelected ? Color.indigo : .clear)
                    .strokeBorder(isSelected ? .clear : Color(.systemGray4), lineWidth: 1.5)
            )
            .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}
