//
//  SettingsView.swift
//  LangSwitch
//
//  Created by user on 28.11.2026.
//

import SwiftUI

struct SettingsView: View {
    
    @Bindable
    var controller: AppController
    
    var body: some View {
        @Bindable var settings = controller.settings
        
        Form {
            Section("Keyboard") {
                sourcePicker(
                    "Left Command (⌘)",
                    selection: $settings.leftCommand
                )
                
                sourcePicker(
                    "Right Command (⌘)",
                    selection: $settings.rightCommand
                )
            }
            
            Section("Security") {
                Picker(
                    "Secure Input",
                    selection: $settings.secureInputPolicy
                ) {
                    ForEach(
                        SecureInputPolicy.allCases,
                        id: \.self
                    ) { policy in
                        Text(policy.title)
                            .tag(policy)
                    }
                }
                
                if controller.settings.secureInputPolicy
                    == .allowModifierTap {
                    Text(
                        "Keyboard shortcuts may trigger "
                        + "language switchig during Secure Input."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            
            Section("General") {
                Toggle(
                    "Launch at Login",
                    isOn: Binding(
                        get: {
                            controller.launchAtLogin
                        },
                        set: {
                            controller.setLaunchAtLogin($0)
                        }
                    )
                )
                
                if let error = controller.loginItemError {
                    Text(error)
                        .foregroundStyle(.red)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 450, height: 320)
    }
    
    private func sourcePicker(
        _ title: String,
        selection: Binding<String>
    ) -> some View {
        let sources = controller.inputSources.availableSources()
        
        return Picker(title, selection: selection) {
            Text("None")
                .tag("")
            
            ForEach(sources) { source in
                Text(source.name)
                    .tag(source.id)
            }
            
            if !selection.wrappedValue.isEmpty,
               !sources.contains(where: {
                   $0.id == selection.wrappedValue
               }) {
                Text("Unavailable input source")
                    .tag(selection.wrappedValue)
            }
        }
    }
}
