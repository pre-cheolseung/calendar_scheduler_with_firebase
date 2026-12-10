//
//  AppIntent.swift
//  ScheduleWidgetExtension
//
//  Created by Cheolseung on 12/9/26.
//

import WidgetKit
import AppIntents

enum WidgetThemeOption: String, AppEnum {
    case system
    case light
    case dark

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Theme"
    static var caseDisplayRepresentations: [WidgetThemeOption: DisplayRepresentation] = [
        .system: "System default",
        .light: "Light mode",
        .dark: "Dark mode"
    ]
}

enum WidgetOpacityOption: String, AppEnum {
    case p100 = "100"
    case p80 = "80"
    case p60 = "60"
    case p40 = "40"
    case p20 = "20"
    case p0 = "0"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Background Opacity"
    static var caseDisplayRepresentations: [WidgetOpacityOption: DisplayRepresentation] = [
        .p100: "100% (Opaque)",
        .p80: "80%",
        .p60: "60%",
        .p40: "40%",
        .p20: "20%",
        .p0: "0% (Transparent)"
    ]

    var doubleValue: Double {
        (Double(rawValue) ?? 100.0) / 100.0
    }
}

struct ConfigurationAppIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Widget Settings"
    static var description = IntentDescription("Customize widget theme and opacity.")

    @Parameter(title: "Theme", default: .system)
    var theme: WidgetThemeOption
}
