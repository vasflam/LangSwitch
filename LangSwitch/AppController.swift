//
//  AppController.swift
//  LangSwitch
//
//  Created by user on 28.11.2026.
//

import AppKit
import Carbon
import Foundation
import Observation

@MainActor
@Observable
final class AppController {
    let inputSources = InputSourceManager()
    let settings = AppSettings()
    
    @ObservationIgnored
    private let keyboardMonitor = KeyboardMonitor()
    
    @ObservationIgnored
    private var watchdog: Task<Void, Never>?
    
    @ObservationIgnored
    private var workspaceObservers: [NSObjectProtocol] = []
    
    @ObservationIgnored
    private var isSleeping = false
    
    // MARK: - Monitoring state
    
    private(set) var monitoringEnabled = true
    private(set) var isMonitoring = false
    private(set) var hasPermission = false
    private(set) var isSecureInput = false
    
    // MARK: - Login item
    
    private(set) var launchAtLogin = LoginItemManager.isEnabled
    private(set) var loginItemError: String?
    
    // MARK: - Initialization
    
    init() {
        keyboardMonitor.onCommandTap = { [weak self] key in
            self?.switchlanguage(key)
        }
        
        observeWorkspace()
        reconcileMonitoring()
        startWatchdog()
    }
    
    // MARK: - Permissions
    
    func refreshPermissions() {
        hasPermission = PermissionManager.hasInputMonitoring
    }
    
    func requestPermission() {
        PermissionManager.requestInputMonitoring()
        refreshPermissions()
        
        if hasPermission {
            start()
        }
    }
    
    // MARK: - Monitoring
    
    func start() {
        monitoringEnabled = true
        reconcileMonitoring()
    }
    
    func stop() {
        monitoringEnabled = false
        reconcileMonitoring()
    }
    
    private func reconcileMonitoring() {
        refreshPermissions()
        
        let secureInput = IsSecureEventInputEnabled()
        
        if isSecureInput != secureInput {
            keyboardMonitor.resetState()
            isSecureInput = secureInput
        }
        
        guard monitoringEnabled,
              hasPermission,
              !isSleeping else {
            keyboardMonitor.stop()
            isMonitoring = false
            return
        }
        
        isMonitoring = keyboardMonitor.start()
    }
    
    // MARK: - Language switching
    
    private func switchlanguage(_ key: CommandKey) {
        guard monitoringEnabled, !isSleeping else {
            keyboardMonitor.resetState()
            return
        }
        
        if IsSecureEventInputEnabled(),
           settings.secureInputPolicy == .disabled {
            return
        }
        
        guard let id = settings.inputSource(for: key),
              inputSources.currentSource()?.id != id else {
            return
        }
        
        inputSources.select(id: id)
    }
    
    // MARK: - Watchdog
    
    private func startWatchdog() {
        guard watchdog == nil else {
            return
        }
        
        watchdog = Task { [weak self] in
            while !Task.isCancelled {
                do {
                    try await Task.sleep(for: .seconds(1))
                } catch {
                    break
                }
                
                guard let self else {
                    break
                }
                
                self.reconcileMonitoring()
                self.refreshLoginItemStatus()
            }
        }
    }
    
    // MARK: - Workspace lifecycle
    
    private func observeWorkspace() {
        let center = NSWorkspace.shared.notificationCenter
        
        let sleepObserver = center.addObserver(
            forName: NSWorkspace.willSleepNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.handleSleep()
            }
        }
        
        let wakeObserver = center.addObserver(
            forName: NSWorkspace.didWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.handleWake()
            }
        }
        
        let activationMonitor = center.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.keyboardMonitor.resetState()
                self?.reconcileMonitoring()
            }
        }
        
        workspaceObservers = [
            sleepObserver,
            wakeObserver,
            activationMonitor,
        ]
    }
    
    private func handleSleep() {
        isSleeping = true
        keyboardMonitor.stop()
        isMonitoring = false
    }
    
    private func handleWake() {
        isSleeping = false
        keyboardMonitor.resetState()
        reconcileMonitoring()
    }
    
    // MARK: - Login item
    
    func setLaunchAtLogin(_ enabled: Bool) {
        loginItemError = nil
        do {
            try LoginItemManager.setEnabled(enabled)
        } catch {
            loginItemError = error.localizedDescription
        }
        
        refreshLoginItemStatus()
    }
    
    func refreshLoginItemStatus() {
        launchAtLogin = LoginItemManager.isEnabled
    }
    
    // MARK: - Shutdown
    
    func shutdown() {
        watchdog?.cancel()
        watchdog = nil
        
        monitoringEnabled = false
        
        keyboardMonitor.stop()
        isMonitoring = false
        
        let center = NSWorkspace.shared.notificationCenter
        
        for observer in workspaceObservers {
            center.removeObserver(observer)
        }
        
        workspaceObservers.removeAll()
    }
}
