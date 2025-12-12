//
//  SmartPlannerApp.swift
//  SmartPlanner
//
//  Created by 濵川桜子 on 2025/12/10.
//

import SwiftUI
import SwiftData

@main
struct SmartPlannerApp: App {
    @State private var googleAuthManager = GoogleAuthManager.shared
    @State private var muscatAuthManager = MUSCATAuthManager.shared
    @State private var locationManager = LocationManager.shared

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Schedule.self,
            Task.self,
            Alarm.self,
            TimetableEntry.self,
            PeriodTime.self,
            UserSettings.self,
            GeoFence.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(googleAuthManager)
                .environment(muscatAuthManager)
                .environment(locationManager)
        }
        .modelContainer(sharedModelContainer)
    }
}
