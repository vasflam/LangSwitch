//
//  InputSourceManager.swift
//  LangSwitch
//
//  Created by user on 28.11.2026.
//

import Carbon
import Foundation

struct InputSource: Identifiable, Hashable {
    let id: String
    let name: String
}

@MainActor
final class InputSourceManager {
    func availableSources() -> [InputSource] {
        sources().compactMap { describe($0) }
    }
    
    func currentSource() -> InputSource? {
        guard let source = TISCopyCurrentKeyboardInputSource()?
            .takeRetainedValue() else {
            return nil
        }
        
        return describe(source)
    }
    
    @discardableResult
    func select(id: String) -> Bool {
        guard let source = sources().first(where: {
            stringProperty($0, kTISPropertyInputSourceID) == id
        }) else {
            return false
        }
        
        let enableStatus = TISEnableInputSource(source)
        let selectStatus = TISSelectInputSource(source)

        return selectStatus == noErr
    }
    
    private func sources() -> [TISInputSource] {
        let filter: [String: Any] = [
            kTISPropertyInputSourceCategory as String:
                kTISCategoryKeyboardInputSource as String,
            
            kTISPropertyInputSourceIsSelectCapable as String:
                true
        ]
        
        guard let result = TISCreateInputSourceList(
            filter as CFDictionary,
            false
        )?.takeRetainedValue() else {
            return []
        }
        
        return result as? [TISInputSource] ?? []
    }
    
    private func describe(
        _ source: TISInputSource
    ) -> InputSource? {
        guard let id = stringProperty(
            source, kTISPropertyInputSourceID
        ), let name = stringProperty(
            source, kTISPropertyLocalizedName
        ) else {
            return nil
        }
        
        return InputSource(id: id, name: name)
    }
    
    private func stringProperty(
        _ source: TISInputSource,
        _ key: CFString
    ) -> String? {
        guard let pointer = TISGetInputSourceProperty(
            source, key
        ) else {
            return nil
        }
        
        return Unmanaged<CFString>
            .fromOpaque(pointer)
            .takeUnretainedValue() as String
    }
}
