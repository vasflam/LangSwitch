import SwiftUI

@main struct LangSwitchApp: App {
    
    @State private var controller = AppController()
    
    var body: some Scene {
        MenuBarExtra(
            "LangSwitch",
            systemImage: controller.isMonitoring
                ? "keyboard"
                : "keyboard.badge.ellipsis"
        ) {
            Text("LangSwitch \(AppInfo.version)")
            
            Divider()
            
            if !controller.hasPermission {
                Text("Permission required")
            } else if !controller.monitoringEnabled {
                Text("Monitoring paused")
            } else if controller.isSecureInput {
                Text("Secure Input active")
            } else if controller.isMonitoring {
                Text("Monitoring active")
            } else {
                Text("Waiting for monitoring")
            }
            
            if !controller.hasPermission {
                Button("Grant Permission") {
                    controller.requestPermission()
                }
            } else if controller.monitoringEnabled {
                Button("Pause") {
                    controller.stop()
                }
            } else {
                Button("Resume") {
                    controller.start()
                }
            }
            
            Divider()
            
            ForEach(controller.inputSources.availableSources()) { source in
                Button(source.name) {
                    controller.inputSources.select(id: source.id)
                }
            }
            
            Divider()
            
            SettingsButton()
            
            Divider()
            
            Button("Quit LangSwitch") {
                controller.shutdown()
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
        
        Settings {
            SettingsView(controller: controller)
        }
    }
}
