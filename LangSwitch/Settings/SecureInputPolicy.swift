//
//  SecureInputPolicy.swift
//  LangSwitch
//
//  Created by user on 28.11.2026.
//

enum SecureInputPolicy: String, CaseIterable, Codable {
    case disabled
    case allowModifierTap
    
    var title: String {
        switch self {
        case .disabled:
            "Disable switching"
            
        case .allowModifierTap:
            "Allow switching"
        }
    }
}
