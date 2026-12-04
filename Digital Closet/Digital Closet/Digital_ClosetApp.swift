//
//  Digital_ClosetApp.swift
//  Digital Closet
//
//  Created by Chelsey LaPointe on 3/24/25.
//

import SwiftUI
import UIKit

@main
struct Digital_ClosetApp: App {
    @AppStorage("username") private var username: String = ""
    let persistence = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            if username.isEmpty {
                WelcomeView()
            } else {
                ContentView(username: username)
                    .environment(\.managedObjectContext,
                                  persistence.container.viewContext)
            }
        }
    }
}
