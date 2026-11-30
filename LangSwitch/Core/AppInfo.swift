//
//  AppInfo.swift
//  LangSwitch
//
//  Created by user on 30.11.2026.
//

import Foundation

enum AppInfo {

    static var version: String {
        Bundle.main.object(
            forInfoDictionaryKey: "CFBundleShortVersionString"
        ) as? String ?? "Unknown"
    }

    static var build: String {
        Bundle.main.object(
            forInfoDictionaryKey: "CFBundleVersion"
        ) as? String ?? "Unknown"
    }

    static var fullVersion: String {
        "\(version) (\(build))"
    }
}
