//
//  LoginItem.swift
//  Tempo
//

import Foundation
import ServiceManagement

/// Start przy logowaniu rejestruje kopię, która akurat działa, a wpis w systemie jest wspólny dla
/// wszystkich kopii o tym samym identyfikatorze. Dlatego ruszamy go tylko z kopii zainstalowanej
/// w Aplikacjach. Kopia z Xcode (Debug, testy) tylko czyta zapisaną wartość, żeby nie przepisać wpisu.
enum LoginItem {
    static func isInstalledCopy(bundlePath: String = Bundle.main.bundlePath) -> Bool {
        bundlePath.hasPrefix("/Applications/")
    }

    static var isEnabled: Bool {
        guard isInstalledCopy() else {
            return UserDefaults.standard.bool(forKey: "launchAtLogin")
        }
        return SMAppService.mainApp.status == .enabled
    }

    static func set(_ enabled: Bool) {
        guard isInstalledCopy() else { return }
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            NSLog("launch at login: %@", error.localizedDescription)
        }
    }
}
