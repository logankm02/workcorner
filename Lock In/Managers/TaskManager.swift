import Foundation
import SwiftUI

/// Manages multiple tasks and their gardens
@MainActor
class TaskManager: ObservableObject {
    @Published var tasks: [Task] = []

    private let tasksKey = "SavedTasks"

    init() {
        loadTasks()

        // Create default tasks if none exist
        if tasks.isEmpty {
            tasks = [
                Task(name: "Walking", icon: "figure.walk"),
                Task(name: "Reading", icon: "book.fill"),
                Task(name: "Studying", icon: "pencil")
            ]
            saveTasks()
        }
    }

    /// Add a new task
    func addTask(_ task: Task) {
        tasks.append(task)
        saveTasks()
    }

    /// Update a task
    func updateTask(_ task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
            saveTasks()
        }
    }

    /// Delete a task
    func deleteTask(_ task: Task) {
        tasks.removeAll { $0.id == task.id }
        saveTasks()
    }

    /// Add minutes to a specific task
    func addMinutes(_ minutes: Int, to taskId: UUID) {
        if let index = tasks.firstIndex(where: { $0.id == taskId }) {
            tasks[index].addMinutes(minutes)
            saveTasks()
        }
    }

    // MARK: - Persistence

    private func saveTasks() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(encoded, forKey: tasksKey)
        }
    }

    private func loadTasks() {
        if let data = UserDefaults.standard.data(forKey: tasksKey),
           let decoded = try? JSONDecoder().decode([Task].self, from: data) {
            tasks = decoded
        }
    }
}
