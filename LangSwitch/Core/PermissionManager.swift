//
//  PermissionManager.swift
//  LangSwitch
//
//  Created by user on 28.11.2026.
//

import CoreGraphics

enum PermissionManager {
    static var hasInputMonitoring: Bool {
        CGPreflightListenEventAccess()
    }
    
    @discardableResult
    static func requestInputMonitoring() -> Bool {
        CGRequestListenEventAccess()
    }
}
