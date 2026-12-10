//
//  ScheduleWidgetExtensionBundle.swift
//  ScheduleWidgetExtension
//
//  Created by Cheolseung on 12/9/26.
//

import WidgetKit
import SwiftUI

@main
struct ScheduleWidgetExtensionBundle: WidgetBundle {
    var body: some Widget {
        CompactScheduleWidget()
        TodayScheduleWidget()
        WeeklyScheduleWidget()
    }
}
