//
//  AppSettings.swift
//  LangSwitch
//
//  Created by user on 28.11.2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class AppSettings {
    
    @ObservationIgnored
    private let defaults: UserDefaults
    
    private enum Key {
        static let leftCommand = "keyboard.leftCommand"
        static let rightCommand = "keyboard.rightCommand"
        static let secureInputPolicy = "security.secureInputPolicy"
    }
    
    var leftCommand: String {
        didSet {
            defaults.set(leftCommand, forKey: Key.leftCommand)
        }
    }
    
    var rightCommand: String {
        didSet {
            defaults.set(rightCommand, forKey: Key.rightCommand)
        }
    }
    
    var secureInputPolicy: SecureInputPolicy {
        didSet {
            defaults.set(
                secureInputPolicy.rawValue,
                forKey: Key.secureInputPolicy
            )
        }
    }
    
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        
        leftCommand = defaults.string(
            forKey: Key.leftCommand
        ) ?? ""
        
        rightCommand = defaults.string(
            forKey: Key.rightCommand
        ) ?? ""
        
        secureInputPolicy = SecureInputPolicy(
            rawValue: defaults.string(
                forKey: Key.secureInputPolicy
            ) ?? ""
        ) ?? .disabled
    }
    
    func inputSource(for key: CommandKey) -> String? {
        let id = switch key {
        case .left:
            leftCommand
        case .right:
            rightCommand
        }
        
        return id
    }
}
