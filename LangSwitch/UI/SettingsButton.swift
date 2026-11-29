//
//  SettingsButton.swift
//  LangSwitch
//
//  Created by user on 28.11.2026.
//

import SwiftUI
import AppKit

struct SettingsButton: View {
    
    @Environment(\.openSettings)
    private var openSettings
    
    var body: some View {
        Button("Settings...") {
            NSApp.activate()
            openSettings()
        }
        .keyboardShortcut(",")
    }
}
