//
//  MainTabView.swift
//  SmartPlanner
//
//  Created by 濵川桜子 on 2025/12/10.
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("ホーム", systemImage: "house.fill")
                }
                .tag(0)

            ScheduleView()
                .tabItem {
                    Label("スケジュール", systemImage: "calendar")
                }
                .tag(1)

            TaskListView()
                .tabItem {
                    Label("課題", systemImage: "checkmark.circle")
                }
                .tag(2)

            AlarmListView()
                .tabItem {
                    Label("アラーム", systemImage: "alarm")
                }
                .tag(3)

            SettingsView()
                .tabItem {
                    Label("設定", systemImage: "gearshape")
                }
                .tag(4)
        }
    }
}

#Preview {
    MainTabView()
        .modelContainer(for: [Schedule.self, Task.self, Alarm.self], inMemory: true)
}
