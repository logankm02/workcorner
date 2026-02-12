import SwiftUI

/// Form for creating or editing a task
struct TaskFormView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var taskManager: TaskManager

    let editingTask: Task?

    @State private var taskName: String = ""
    @State private var selectedIcon: String = "star.fill"
    @State private var selectedStyle: GardenStyle = .library

    // Common SF Symbol icons for activities
    let availableIcons = [
        "figure.walk", "figure.run", "bicycle", "figure.yoga",
        "book.fill", "pencil", "graduationcap.fill", "brain.head.profile",
        "music.note", "paintbrush.fill", "camera.fill", "gamecontroller.fill",
        "heart.fill", "star.fill", "flame.fill", "bolt.fill",
        "leaf.fill", "moon.fill", "sun.max.fill", "sparkles"
    ]

    let iconColors: [Color] = [
        AppColors.neonCyan,
        AppColors.neonPink,
        AppColors.neonPurple,
        AppColors.neonGreen
    ]

    init(taskManager: TaskManager, editingTask: Task? = nil) {
        self.taskManager = taskManager
        self.editingTask = editingTask

        if let task = editingTask {
            _taskName = State(initialValue: task.name)
            _selectedIcon = State(initialValue: task.icon)
            _selectedStyle = State(initialValue: task.style)
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.darkBG
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Activity Name Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("ACTIVITY NAME")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(AppColors.textMuted)
                                .tracking(1)

                            TextField("e.g., Reading, Walking, Meditation", text: $taskName)
                                .font(.system(size: 18, weight: .medium, design: .rounded))
                                .foregroundColor(AppColors.textPrimary)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(AppColors.cardBG)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(AppColors.neonCyan.opacity(0.3), lineWidth: 1)
                                        )
                                )
                        }

                        // Visual Style Selection
                        VStack(alignment: .leading, spacing: 12) {
                            Text("VISUAL STYLE")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(AppColors.textMuted)
                                .tracking(1)

                            Picker("Style", selection: $selectedStyle) {
                                ForEach(GardenStyle.allCases, id: \.self) { style in
                                    Text(style.displayName).tag(style)
                                }
                            }
                            .pickerStyle(.segmented)
                            .padding(.horizontal, 4)

                            // Style descriptions
                            HStack(spacing: 12) {
                                Image(systemName: selectedStyle == .nature ? "leaf.fill" : "book.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(AppColors.neonCyan)

                                Text(selectedStyle == .nature ? "Grow flowers & plants on grass" : "Fill empty shelves with books")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(AppColors.textSecondary)
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(AppColors.cardBG)
                            )
                        }

                        // Icon Selection
                        VStack(alignment: .leading, spacing: 12) {
                            Text("CHOOSE ICON")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(AppColors.textMuted)
                                .tracking(1)

                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                                ForEach(Array(availableIcons.enumerated()), id: \.element) { index, icon in
                                    let color = iconColors[index % iconColors.count]

                                    Button {
                                        withAnimation(.spring(response: 0.3)) {
                                            selectedIcon = icon
                                        }
                                    } label: {
                                        Image(systemName: icon)
                                            .font(.system(size: 24, weight: .semibold))
                                            .foregroundColor(selectedIcon == icon ? AppColors.darkBG : color)
                                            .frame(width: 60, height: 60)
                                            .background(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(selectedIcon == icon ? color : AppColors.cardBG)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 12)
                                                            .stroke(color.opacity(0.3), lineWidth: 1)
                                                    )
                                            )
                                    }
                                }
                            }
                        }

                        Spacer(minLength: 40)
                    }
                    .padding()
                }
            }
            .navigationTitle(editingTask == nil ? "New Activity" : "Edit Activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppColors.darkBG, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(AppColors.textSecondary)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(editingTask == nil ? "Add" : "Save") {
                        saveTask()
                    }
                    .foregroundColor(AppColors.neonCyan)
                    .disabled(taskName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func saveTask() {
        let trimmedName = taskName.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }

        if let existing = editingTask {
            var updated = existing
            updated.name = trimmedName
            updated.icon = selectedIcon
            updated.style = selectedStyle
            taskManager.updateTask(updated)
        } else {
            let newTask = Task(name: trimmedName, icon: selectedIcon, style: selectedStyle)
            taskManager.addTask(newTask)
        }

        dismiss()
    }
}
