//
//  settingView.swift
//  TheGreenCatalog
//
//  Created by Leo Zheng on 11/15/26.
//

import SwiftUI

enum AppAppearance: String {
    case system, light, dark

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

struct SettingsView: View {
    @Binding var appearance: AppAppearance

    var body: some View {
        NavigationStack {
            Form {
                Picker("Appearance", selection: $appearance) {
                    Text("System").tag(AppAppearance.system)
                    Text("Light").tag(AppAppearance.light)
                    Text("Dark").tag(AppAppearance.dark)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

