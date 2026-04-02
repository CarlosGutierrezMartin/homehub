import Foundation
import SwiftUI

// MARK: - AppState (translates AppContext.tsx)

@MainActor
class AppState: ObservableObject {

    // MARK: Published State

    @Published var currentUser: User? {
        didSet { save(currentUser, forKey: "homehub_currentUser") }
    }

    @Published var users: [User] {
        didSet { save(users, forKey: "homehub_users") }
    }

    @Published var tasks: [HomeTask] {
        didSet { save(tasks, forKey: "homehub_tasks") }
    }

    @Published var rewards: [Reward]

    @Published var isAddingTask = false

    /// Toast message to show briefly at the top of the screen.
    @Published var toastMessage: String?

    // MARK: Init

    init() {
        // Load persisted data or fall back to seed data
        self.users = Self.load(forKey: "homehub_users") ?? Self.initialUsers
        self.tasks = Self.load(forKey: "homehub_tasks") ?? Self.initialTasks
        self.currentUser = Self.load(forKey: "homehub_currentUser")
        self.rewards = Self.initialRewards
    }

    // MARK: - Actions

    func login(userId: String) {
        if let user = users.first(where: { $0.id == userId }) {
            currentUser = user
        }
    }

    func logout() {
        currentUser = nil
    }

    func completeTask(taskId: String) {
        guard let index = tasks.firstIndex(where: { $0.id == taskId }) else { return }
        tasks[index].status = .done

        let task = tasks[index]

        guard let assignedId = task.assignedTo,
              let userIndex = users.firstIndex(where: { $0.id == assignedId }) else { return }

        var user = users[userIndex]
        let newPoints = user.points + task.points
        let newLevel = newPoints / 100 + 1

        // Badge logic
        var newBadges = user.badges ?? []
        if newPoints >= 200 {
            if let i = newBadges.firstIndex(where: { $0.name == "Streak" && !$0.unlocked }) {
                newBadges[i].unlocked = true
                showToast("Badge Unlocked: \(newBadges[i].name) \(newBadges[i].icon)!")
            }
        }
        if newPoints >= 300 {
            if let i = newBadges.firstIndex(where: { $0.name == "Cleaner" && !$0.unlocked }) {
                newBadges[i].unlocked = true
                showToast("Badge Unlocked: \(newBadges[i].name) \(newBadges[i].icon)!")
            }
        }

        if newLevel > (user.level ?? 1) {
            showToast("Level Up! You are now level \(newLevel)!")
        }

        user.points = newPoints
        user.level = newLevel
        user.badges = newBadges
        users[userIndex] = user

        showToast("Task completed! +\(task.points) points")

        // Sync currentUser if it's the same person
        if currentUser?.id == assignedId {
            currentUser = user
        }
    }

    func redeemReward(rewardId: String) {
        guard let reward = rewards.first(where: { $0.id == rewardId }),
              var user = currentUser,
              user.points >= reward.cost else {
            showToast("Not enough points!")
            return
        }

        user.points -= reward.cost
        if let i = users.firstIndex(where: { $0.id == user.id }) {
            users[i] = user
        }
        currentUser = user
        showToast("Redeemed \(reward.title)!")
    }

    func addTask(_ draft: TaskDraft) {
        let newTask = HomeTask(
            id: "t\(Int(Date().timeIntervalSince1970 * 1000))",
            title: draft.title,
            dueDate: draft.dueDate,
            tag: draft.tag,
            priority: draft.priority,
            points: draft.points,
            status: .pending,
            assignedTo: draft.assignedTo,
            estimatedTime: nil
        )
        tasks.append(newTask)
        showToast("Task added successfully!")
    }

    func deleteTask(taskId: String) {
        tasks.removeAll { $0.id == taskId }
        showToast("Task deleted.")
    }

    // MARK: - Toast Helper

    func showToast(_ message: String) {
        toastMessage = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
            if self?.toastMessage == message {
                self?.toastMessage = nil
            }
        }
    }

    // MARK: - Persistence Helpers

    private func save<T: Encodable>(_ value: T, forKey key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private static func load<T: Decodable>(forKey key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}

// MARK: - Task Draft (for the add-task form)

struct TaskDraft {
    var title: String = ""
    var tag: String = TaskTag.general.rawValue
    var priority: TaskPriority = .medium
    var points: Int = 10
    var dueDate: Date = .now
    var assignedTo: String? = nil
}

// MARK: - Seed Data

extension AppState {

    static let initialUsers: [User] = [
        User(id: "1", name: "Sarah", role: .parent, avatar: "👩", points: 245, streak: 5),
        User(id: "2", name: "James", role: .parent, avatar: "👨", points: 210, streak: 3),
        User(id: "3", name: "Emma", role: .child, avatar: "👧", points: 185, level: 3, streak: 2, badges: [
            Badge(id: "b1", name: "Star",    icon: "⭐", unlocked: true),
            Badge(id: "b2", name: "Streak",  icon: "🔥", unlocked: true),
            Badge(id: "b3", name: "Cleaner", icon: "🧹", unlocked: false),
        ]),
        User(id: "4", name: "Tommy", role: .child, avatar: "👦", points: 120, level: 5, streak: 1, badges: [
            Badge(id: "b1", name: "Star",   icon: "⭐", unlocked: true),
            Badge(id: "b2", name: "Streak", icon: "🔥", unlocked: false),
        ]),
    ]

    static let initialTasks: [HomeTask] = [
        HomeTask(id: "t1", title: "Clean kitchen counters",
                 dueDate: .now, tag: "Kitchen", priority: .medium,
                 points: 50, status: .pending, assignedTo: "3", estimatedTime: 20),
        HomeTask(id: "t2", title: "Take out trash",
                 dueDate: .now, tag: "General", priority: .high,
                 points: 30, status: .done, assignedTo: "4", estimatedTime: 10),
        HomeTask(id: "t3", title: "Vacuum living room",
                 dueDate: Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now,
                 tag: "Living Room", priority: .low,
                 points: 40, status: .pending, assignedTo: "3", estimatedTime: 15),
        HomeTask(id: "t4", title: "Make your bed",
                 dueDate: .now, tag: "Bedroom", priority: .medium,
                 points: 20, status: .pending, assignedTo: "4", estimatedTime: 5),
    ]

    static let initialRewards: [Reward] = [
        Reward(id: "r1", title: "30min Gaming Time", cost: 100, icon: "🎮"),
        Reward(id: "r2", title: "Ice Cream Trip",    cost: 200, icon: "🍦"),
        Reward(id: "r3", title: "Choose Movie Night", cost: 150, icon: "🍿"),
    ]
}
