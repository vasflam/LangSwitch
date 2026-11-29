//
//  KeyboardMonitor.swift
//  LangSwitch
//
//  Created by user on 28.11.2026.
//

import CoreGraphics
import Foundation
import IOKit.hidsystem

@MainActor
final class KeyboardMonitor {
    
    private var stateMachine = ModifierStateMachine()
    
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    
    var onCommandTap: ((CommandKey) -> Void)?
    
    var isRunning: Bool {
        guard let eventTap else {
            return false
        }
        
        return CGEvent.tapIsEnabled(tap: eventTap)
    }
    
    @discardableResult
    func start() -> Bool {
        if isRunning {
            return true
        }
        
        
        stop()
        
        guard PermissionManager.hasInputMonitoring else {
            return false
        }
        
        guard eventTap == nil else {
            return isRunning
        }
        
        let eventTypes: [CGEventType] = [
            .flagsChanged,
            .keyDown,
            .keyUp,
            .leftMouseDown,
            .rightMouseDown,
            .otherMouseDown,
            .leftMouseUp,
            .rightMouseUp,
            .otherMouseUp,
            .scrollWheel
        ]
        
        let mask = eventTypes.reduce(CGEventMask(0)) {
            $0 | (1 << $1.rawValue)
        }
        
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .tailAppendEventTap,
            options: .listenOnly,
            eventsOfInterest: mask,
            callback: { _, type, event, context in
                guard let context else {
                    return Unmanaged.passUnretained(event)
                }
                
                MainActor.assumeIsolated{
                    let monitor = Unmanaged<KeyboardMonitor>
                        .fromOpaque(context)
                        .takeUnretainedValue()
                    
                    monitor.handle(type: type, event: event)
                }
                
                return Unmanaged.passUnretained(event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            return false
        }
        
        guard let source = CFMachPortCreateRunLoopSource(
            kCFAllocatorDefault,
            tap,
            0
        ) else {
            CFMachPortInvalidate(tap)
            return false
        }
        
        eventTap = tap
        runLoopSource = source
        
        CFRunLoopAddSource(
            CFRunLoopGetMain(),
            source,
            .commonModes
        )
        
        CGEvent.tapEnable(tap: tap, enable: true)
        
        return true
    }
    
    func stop() {
        if let eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
            CFMachPortInvalidate(eventTap)
        }
        
        if let runLoopSource {
            CFRunLoopRemoveSource(
                CFRunLoopGetMain(),
                runLoopSource,
                .commonModes
            )
        }
        
        runLoopSource =  nil
        eventTap = nil
        stateMachine.reset()
    }
    
    func resetState() {
        stateMachine.reset()
    }
    
    private func handle(
        type: CGEventType,
        event: CGEvent
    ) {
        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            stateMachine.reset()

            if let eventTap {
                CGEvent.tapEnable(
                    tap: eventTap,
                    enable: true
                )
            }

        case .flagsChanged:
            handleFlagsChanged(event)

        case .keyDown, .keyUp,
             .leftMouseDown, .rightMouseDown, .otherMouseDown,
             .leftMouseUp, .rightMouseUp, .otherMouseUp,
             .scrollWheel:

            stateMachine.cancel()

        default:
            break
        }
    }
    
    private func handleFlagsChanged(_ event: CGEvent) {
        let keyCode = event.getIntegerValueField(
            .keyboardEventKeycode
        )

        let key: CommandKey
        let deviceMask: UInt64

        switch keyCode {
        case 55:
            key = .left
            deviceMask = UInt64(NX_DEVICELCMDKEYMASK)

        case 54:
            key = .right
            deviceMask = UInt64(NX_DEVICERCMDKEYMASK)

        default:
            stateMachine.cancel()
            return
        }

        let flags = event.flags

        let isPressed = (flags.rawValue & deviceMask) != 0

        let anyCommandPressed = flags.contains(.maskCommand)

        let otherCommandMask = UInt64(
            key == .left
                ? NX_DEVICERCMDKEYMASK
                : NX_DEVICELCMDKEYMASK
        )

        let otherCommandPressed =
            (flags.rawValue & otherCommandMask) != 0

        let otherModifiers: CGEventFlags = [
            .maskShift,
            .maskControl,
            .maskAlternate,
            .maskSecondaryFn
        ]

        let otherModifiersPressed =
            otherCommandPressed ||
            !flags.intersection(otherModifiers).isEmpty

        if let command = stateMachine.commandChanged(
            key,
            isPressed: isPressed,
            anyCommandPressed: anyCommandPressed,
            otherModifiersPressed: otherModifiersPressed
        ) {
            onCommandTap?(command)
        }
    }
}
