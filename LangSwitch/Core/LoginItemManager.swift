//
//  LoginItemManager.swift
//  LangSwitch
//
//  Created by user on 28.11.2026.
//

import ServiceManagement

@MainActor
enum LoginItemManager {
    static var status: SMAppService.Status {
        SMAppService.mainApp.status
    }
    
    static var isEnabled: Bool {
        status == .enabled
    }
    
    static func setEnabled(_ enabled: Bool) throws {
        let service = SMAppService.mainApp
        
        if enabled {
            if service.status != .enabled {
                try service.register()
            }
        } else {
            if service.status == .enabled ||
                service.status == .requiresApproval {
                    try service.unregister()
            }
        }
    }
    
    static func openSystemSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }
}
