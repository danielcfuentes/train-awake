import SwiftUI

/// Requests location and notification permission. Copy from PLANNING: "So we can alert you one stop before your destination."
struct OnboardingView: View {
    var onComplete: () -> Void

    @State private var locationGranted = false
    @State private var notificationGranted = false

    var body: some View {
        VStack(spacing: 24) {
            Text("Train Awake")
                .font(.largeTitle)
                .fontWeight(.bold)
            Text("One stop away. We've got you.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Text("We need two permissions so we can alert you one stop before your destination.")
                .font(.body)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
                .padding(.top, 8)

            VStack(alignment: .leading, spacing: 12) {
                PermissionRow(
                    title: "Location",
                    subtitle: "Used only to detect when you're one stop before your destination.",
                    granted: $locationGranted,
                    action: requestLocation
                )
                PermissionRow(
                    title: "Notifications",
                    subtitle: "To ring and buzz when you're one stop away, even if the app is in the background.",
                    granted: $notificationGranted,
                    action: requestNotification
                )
            }
            .padding()

            Spacer()

            Button("Continue") {
                onComplete()
            }
            .buttonStyle(.borderedProminent)
            .padding(.bottom, 32)
        }
        .padding(.top, 48)
    }

    private func requestLocation() {
        // Agent 3 will use CLLocationManager here; for now we just flip for UI.
        locationGranted = true
    }

    private func requestNotification() {
        // Agent 4 will request UNUserNotificationCenter permission here.
        notificationGranted = true
    }
}

private struct PermissionRow: View {
    let title: String
    let subtitle: String
    @Binding var granted: Bool
    let action: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            if granted {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            } else {
                Button("Allow", action: action)
                    .buttonStyle(.bordered)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    OnboardingView(onComplete: {})
}
