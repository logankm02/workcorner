import SwiftUI

/// Main view showing all tasks in a grid layout
struct TaskListView: View {
    @StateObject private var taskManager = TaskManager()
    @State private var showingAddTask = false
    @State private var editingTask: Task?
    @State private var showingInfo = false

    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        NavigationView {
            ZStack {
                // Background image - full screen
                Image("bg_library_sunset")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .ignoresSafeArea()

                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(taskManager.tasks) { task in
                            NavigationLink(destination: TaskDetailView(task: task, taskManager: taskManager)) {
                                TaskCard(task: task)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .contextMenu {
                                Button {
                                    editingTask = task
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }

                                Button(role: .destructive) {
                                    withAnimation(.spring(response: 0.3)) {
                                        taskManager.deleteTask(task)
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }

                        // Add new task card
                        Button {
                            showingAddTask = true
                        } label: {
                            AddTaskCard()
                        }
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.cozyBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingInfo = true
                    } label: {
                        Image(systemName: "info.circle")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.cozyGold)
                    }
                }
            }
            .sheet(isPresented: $showingAddTask) {
                TaskFormView(taskManager: taskManager)
            }
            .sheet(item: $editingTask) { task in
                TaskFormView(taskManager: taskManager, editingTask: task)
            }
            .sheet(isPresented: $showingInfo) {
                InfoView()
            }
        }
        .preferredColorScheme(.dark)
    }
}

/// Info view explaining how the app works
struct InfoView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                Color.cozyBackground
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            Text("HOW IT WORKS")
                                .font(.pixel(size: 32))
                                .foregroundColor(.cozyCream)

                            Text("Your productivity companion with visual progress tracking")
                                .font(.pixel(size: 16))
                                .foregroundColor(.cozyCream.opacity(0.8))
                        }

                        // Feature sections
                        InfoSection(
                            icon: "plus.circle.fill",
                            title: "Create Activities",
                            description: "Add activities you want to track - studying, reading, exercising, or any productive task."
                        )

                        InfoSection(
                            icon: "timer",
                            title: "Track Your Time",
                            description: "Tap an activity to start the timer. Your progress is saved automatically every minute."
                        )

                        InfoSection(
                            icon: "book.fill",
                            title: "Watch Your Library Grow",
                            description: "Choose the Library theme to see your progress visualized as bookshelves filling up. Each 15 minutes of work adds more books to your collection."
                        )

                        InfoSection(
                            icon: "leaf.fill",
                            title: "Or Grow a Garden",
                            description: "Prefer nature? The Garden theme spawns flowers and plants as you work. Watch your garden flourish with every session."
                        )

                        InfoSection(
                            icon: "bell.fill",
                            title: "Live Activity Support",
                            description: "Keep track of your current session in the Dynamic Island or Lock Screen while the app is running."
                        )

                        // Social Media Blocker Instructions
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 12) {
                                Image(systemName: "hand.raised.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(.cozyGold)

                                Text("SOCIAL MEDIA BLOCKER")
                                    .font(.pixel(size: 24))
                                    .foregroundColor(.cozyCream)
                            }

                            Text("Get reminded before scrolling social media:")
                                .font(.pixel(size: 14))
                                .foregroundColor(.cozyCream.opacity(0.8))
                                .padding(.bottom, 4)

                            TipRow(text: "Open the Shortcuts app on your iPhone")
                            TipRow(text: "Tap Automation tab > + > Create Personal Automation")
                            TipRow(text: "Select App > Choose an app (Instagram, TikTok, etc.) > Is Opened")
                            TipRow(text: "Tap Next > Add Action > Search 'Task Reminder'")
                            TipRow(text: "Select the Task Reminder action from Work Corner")
                            TipRow(text: "Toggle off 'Ask Before Running' > Done")
                            TipRow(text: "Repeat for each social media app you want reminders for")
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.cozyBackground.opacity(0.6))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.cozyWood, lineWidth: 2)
                                )
                        )
                    }
                    .padding()
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.cozyBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("DONE") {
                        dismiss()
                    }
                    .font(.pixel(size: 16))
                    .foregroundColor(.cozyGold)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

/// Info section component
struct InfoSection: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(.cozyGold)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(title.uppercased())
                    .font(.pixel(size: 20))
                    .foregroundColor(.cozyCream)

                Text(description)
                    .font(.pixel(size: 14))
                    .foregroundColor(.cozyCream.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Tip row component
struct TipRow: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(Color.cozyGold)
                .frame(width: 6, height: 6)
                .padding(.top, 6)

            Text(text)
                .font(.pixel(size: 14))
                .foregroundColor(.cozyCream.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Individual task card widget
struct TaskCard: View {
    let task: Task

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Icon
            HStack {
                Image(systemName: task.icon)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(.cozyGold)

                Spacer()
            }

            Spacer()

            // Task name - using pixel font
            Text(task.name.uppercased())
                .font(.pixel(size: 20))
                .foregroundColor(.cozyCream)
                .lineLimit(2)

            // Time stats
            HStack(spacing: 4) {
                Image(systemName: "clock.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.cozyGold)

                Text("\(task.totalMinutes) MIN")
                    .font(.pixel(size: 14))
                    .foregroundColor(.cozyCream.opacity(0.8))
            }
        }
        .padding(16)
        .frame(height: 160)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.cozyBackground.opacity(0.8)) // Semi-transparent so sunset shows through
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.cozyWood, lineWidth: 2)
                )
        )
    }
}

/// Add new task card
struct AddTaskCard: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 40))
                .foregroundColor(.cozyGold)

            Text("NEW ACTIVITY")
                .font(.pixel(size: 18))
                .foregroundColor(.cozyCream)
        }
        .frame(height: 160)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.cozyBackground.opacity(0.6)) // More transparent for "add" card
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(
                            style: StrokeStyle(lineWidth: 2, dash: [8])
                        )
                        .foregroundColor(Color.cozyWood.opacity(0.6))
                )
        )
    }
}
