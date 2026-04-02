import Foundation

// MARK: - Role

enum Role: String, Codable, CaseIterable {
    case parent
    case child
}

// MARK: - Badge

struct Badge: Codable, Identifiable {
    let id: String
    var name: String
    var icon: String
    var unlocked: Bool
}

// MARK: - User

struct User: Codable, Identifiable {
    let id: String
    var name: String
    var role: Role
    var avatar: String   // Emoji string e.g. "👩"
    var points: Int
    var level: Int?
    var streak: Int?
    var badges: [Badge]?
}

// MARK: - Task Status & Priority

enum TaskStatus: String, Codable {
    case pending
    case inProgress = "in-progress"
    case done
}

enum TaskPriority: String, Codable, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
}

// MARK: - Task

struct HomeTask: Codable, Identifiable {
    let id: String
    var title: String
    var dueDate: Date
    var tag: String
    var priority: TaskPriority
    var points: Int
    var status: TaskStatus
    var assignedTo: String?      // User ID
    var estimatedTime: Int?      // Minutes
}

// MARK: - Reward

struct Reward: Codable, Identifiable {
    let id: String
    var title: String
    var cost: Int
    var icon: String   // Emoji string
}

// MARK: - Tag Options (for picker)

enum TaskTag: String, CaseIterable {
    case general = "General"
    case bedroom = "Bedroom"
    case kitchen = "Kitchen"
    case bathroom = "Bathroom"
    case livingRoom = "Living Room"
    case homework = "Homework"
}
