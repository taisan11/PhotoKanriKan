//
//  PhotoKanriKanApp.swift
//  PhotoKanriKan
//
//  Created by taisan11 on 2025/12/29.
//

import SwiftUI
import SwiftData

@main
struct PhotoKanriKanApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(items: [])
        }
        .modelContainer(for: PhotoItem.self)
    }
}
 
