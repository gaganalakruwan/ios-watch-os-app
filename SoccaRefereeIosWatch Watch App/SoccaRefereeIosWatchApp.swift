//
//  SoccaRefereeIosWatchApp.swift
//  SoccaRefereeIosWatch Watch App
//
//  Created by Gagana Lakruwan on 30/4/2569 BE.
//

import SwiftUI

@main
struct SoccaRefereeIosWatch_Watch_AppApp: App {
    @State private var appStore = AppStore()

    var body: some Scene {
        WindowGroup {
            AppNavigation()
                .environment(appStore)
        }
    }
}
