import SwiftUI

struct SetupInstructionsView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                PixelPalette.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 25) {
                        Text("Garden Reminders")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(PixelPalette.text)
                            .padding(.bottom, 10)

                        VStack(alignment: .leading, spacing: 15) {
                            Text("How it Works")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(PixelPalette.text)

                            Text("Set up garden reminders to get notified when you open social media apps. Each reminder encourages you to take a walk and grow your pixel garden.")
                                .foregroundColor(PixelPalette.textLight)
                        }

                        Divider()

                        VStack(alignment: .leading, spacing: 20) {
                            Text("Setup Steps")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(PixelPalette.text)

                            InstructionStep(
                                number: 1,
                                title: "Open Shortcuts App",
                                description: "Launch the Shortcuts app on your iPhone"
                            )

                            InstructionStep(
                                number: 2,
                                title: "Create Automation",
                                description: "Tap 'Automation' → '+' to create a new automation"
                            )

                            InstructionStep(
                                number: 3,
                                title: "Choose App Trigger",
                                description: "Select 'App' and choose Instagram, TikTok, or YouTube"
                            )

                            InstructionStep(
                                number: 4,
                                title: "Set to 'Is Opened'",
                                description: "Make sure 'Is Opened' is selected, then tap 'Next'"
                            )

                            InstructionStep(
                                number: 5,
                                title: "Add Garden Reminder",
                                description: "Search for 'Garden Reminder' and add it"
                            )

                            InstructionStep(
                                number: 6,
                                title: "Configure Settings",
                                description: "Turn off 'Ask Before Running' so it runs automatically"
                            )

                            InstructionStep(
                                number: 7,
                                title: "Repeat for Other Apps",
                                description: "Create similar automations for each app you want to monitor"
                            )
                        }

                        Divider()

                        VStack(alignment: .leading, spacing: 15) {
                            Text("Tips")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(PixelPalette.text)

                            BulletPoint(text: "Notifications appear without opening the app")
                            BulletPoint(text: "Tap the notification to start walking")
                            BulletPoint(text: "Walking grows your pixel garden over time")
                            BulletPoint(text: "Your garden progress is saved forever")
                        }
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(PixelPalette.uiGreen)
                }
            }
        }
    }
}

struct InstructionStep: View {
    let number: Int
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            ZStack {
                Circle()
                    .fill(PixelPalette.uiGreen)
                    .frame(width: 30, height: 30)

                Text("\(number)")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(PixelPalette.text)

                Text(description)
                    .font(.subheadline)
                    .foregroundColor(PixelPalette.textLight)
            }
        }
    }
}

struct BulletPoint: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text("•")
                .foregroundColor(PixelPalette.uiGreen)
                .font(.system(size: 20))

            Text(text)
                .font(.subheadline)
                .foregroundColor(PixelPalette.textLight)
        }
    }
}

struct SetupInstructionsView_Previews: PreviewProvider {
    static var previews: some View {
        SetupInstructionsView()
    }
}
