//
//  AlarmOverlayView.swift
//  Train Awake — Agent 4: In-app "Alarm!" UI with Dismiss and Snooze.
//

import SwiftUI

/// Full-screen overlay shown when AlertService is in .ringing state. Dismiss and Snooze call back into AlertService.
struct AlarmOverlayView: View {
    @ObservedObject var alertService: AlertService
    var destinationStopName: String?
    
    @ViewBuilder
    var body: some View {
        if case .ringing(let name) = alertService.alarmPhase {
            alarmContent(destinationStopName: name ?? destinationStopName)
        }
    }
    
    private func alarmContent(destinationStopName: String?) -> some View {
        ZStack {
            Color.orange.opacity(0.3)
                .ignoresSafeArea()
            VStack(spacing: 24) {
                Text("Alarm!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                if let stop = destinationStopName, !stop.isEmpty {
                    Text("One stop until \(stop)")
                        .font(.title3)
                        .multilineTextAlignment(.center)
                } else {
                    Text("One stop until your destination")
                        .font(.title3)
                }
                HStack(spacing: 20) {
                    Button("Snooze (30s)") {
                        alertService.snooze()
                    }
                    .buttonStyle(.borderedProminent)
                    Button("Dismiss") {
                        alertService.dismiss()
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding(40)
        }
    }
}
