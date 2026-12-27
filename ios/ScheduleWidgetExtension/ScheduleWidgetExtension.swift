//
//  ScheduleWidgetExtension.swift
//  ScheduleWidgetExtension
//
//  Created by Cheolseung on 12/9/26.
//

import WidgetKit
import SwiftUI

private let appGroupId = "group.com.example.calendarScheduler"

private func headerColor(dayType: String, isDark: Bool, accent: Color) -> Color {
    switch dayType {
    case "sunday":
        return isDark ? Color(red: 1.0, green: 0.42, blue: 0.42) : Color(red: 1.0, green: 0.322, blue: 0.322)
    case "saturday":
        return isDark ? Color(red: 0.392, green: 0.710, blue: 0.965) : Color(red: 0.267, green: 0.541, blue: 1.0)
    default:
        return accent
    }
}

// 위젯 타임라인 데이터 모델
struct ScheduleEntry: TimelineEntry {
    let date: Date
    let configuration: ConfigurationAppIntent
    let todayDayType: String
    let widgetDate: String   // 4x2 Today 위젯용 상단 날짜 (공휴일 포함)
    let widgetCount: Int
    let widgetCountText: String
    let widgetEmptyText: String
    let compactDate: String   // 2x1 Compact 위젯용 상단 날짜 (날짜만 표시)
    let compactItems: [String]
    let todayItems: [String]
    let weeklyRange: String
    let weeklyCount: Int
    let weeklyCountText: String
    let weeklyEmptyLeft: String
    let weeklyEmptyRight: String
    let weeklyLeft: [String]
    let weeklyRight: [String]
}

// App Group SharedPreferences(UserDefaults)에서 Flutter 데이터 읽기
struct ScheduleProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> ScheduleEntry {
        ScheduleEntry(
            date: Date(),
            configuration: ConfigurationAppIntent(),
            todayDayType: "normal",
            widgetDate: "Dec 10 (Thu)",
            widgetCount: 2,
            widgetCountText: "2 schedules",
            widgetEmptyText: "No schedules today!",
            compactDate: "Dec 10 (Thu)",
            compactItems: ["09:00 Team Meeting", "+ 1 more"],
            todayItems: ["09:00  Team Meeting  📍 Gangnam", "14:00  Dentist"],
            weeklyRange: "Dec 6 - Dec 12",
            weeklyCount: 3,
            weeklyCountText: "3 schedules",
            weeklyEmptyLeft: "No schedules! (Sun-Wed)",
            weeklyEmptyRight: "No schedules! (Thu-Sat)",
            weeklyLeft: ["▸ Sun 6\n  • 10:00 Brunch"],
            weeklyRight: ["▸ Thu 10\n  • 09:00 Team Meeting"]
        )
    }

    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> ScheduleEntry {
        loadEntry(for: configuration)
    }

    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<ScheduleEntry> {
        let entry = loadEntry(for: configuration)
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        return Timeline(entries: [entry], policy: .after(nextUpdate))
    }

    private func loadEntry(for configuration: ConfigurationAppIntent) -> ScheduleEntry {
        let defaults = UserDefaults(suiteName: appGroupId)
        
        let todayDayType = defaults?.string(forKey: "today_day_type") ?? "normal"

        let rawWidgetDate = defaults?.string(forKey: "widget_date") ?? "Today"
        let resolvedWidgetDate = rawWidgetDate.isEmpty ? "Today" : rawWidgetDate

        let rawCompactDate = defaults?.string(forKey: "compact_date") ?? ""
        let resolvedCompactDate = rawCompactDate.isEmpty ? resolvedWidgetDate : rawCompactDate

        let widgetCount = defaults?.integer(forKey: "widget_count") ?? 0
        let widgetCountText = defaults?.string(forKey: "widget_count_text") ?? "\(widgetCount) schedules"
        let widgetEmptyText = defaults?.string(forKey: "widget_empty_text") ?? "No schedules today!"
        let compactItems = decodeStringArray(defaults?.string(forKey: "compact_items_json"))
        let todayItems = decodeStringArray(defaults?.string(forKey: "widget_items_json"))

        let weeklyRange = defaults?.string(forKey: "weekly_range") ?? "This Week"
        let weeklyCount = defaults?.integer(forKey: "weekly_count") ?? 0
        let weeklyCountText = defaults?.string(forKey: "weekly_count_text") ?? "\(weeklyCount) schedules"
        let weeklyEmptyLeft = defaults?.string(forKey: "weekly_empty_left") ?? "No schedules! (Sun-Wed)"
        let weeklyEmptyRight = defaults?.string(forKey: "weekly_empty_right") ?? "No schedules! (Thu-Sat)"
        let weeklyLeft = decodeStringArray(defaults?.string(forKey: "weekly_left_json"))
        let weeklyRight = decodeStringArray(defaults?.string(forKey: "weekly_right_json"))

        return ScheduleEntry(
            date: Date(),
            configuration: configuration,
            todayDayType: todayDayType,
            widgetDate: resolvedWidgetDate,
            widgetCount: widgetCount,
            widgetCountText: widgetCountText,
            widgetEmptyText: widgetEmptyText,
            compactDate: resolvedCompactDate,
            compactItems: compactItems,
            todayItems: todayItems,
            weeklyRange: weeklyRange.isEmpty ? "This Week" : weeklyRange,
            weeklyCount: weeklyCount,
            weeklyCountText: weeklyCountText,
            weeklyEmptyLeft: weeklyEmptyLeft,
            weeklyEmptyRight: weeklyEmptyRight,
            weeklyLeft: weeklyLeft,
            weeklyRight: weeklyRight
        )
    }

    private func decodeStringArray(_ json: String?) -> [String] {
        guard let json = json, let data = json.data(using: .utf8),
              let array = try? JSONSerialization.jsonObject(with: data) as? [String] else {
            return []
        }
        return array
    }
}

// 테마(System/Light/Dark) 및 배경 공통 컨테이너
struct WidgetCardContainer<Content: View>: View {
    @Environment(\.colorScheme) var systemColorScheme
    let configuration: ConfigurationAppIntent
    @ViewBuilder let content: (_ isDark: Bool) -> Content

    private var isDark: Bool {
        switch configuration.theme {
        case .light: return false
        case .dark: return true
        case .system: return systemColorScheme == .dark
        }
    }

    var body: some View {
        let bgColor = isDark ? Color(red: 0.118, green: 0.118, blue: 0.141) : Color.white
        let borderColor = isDark ? Color(red: 0.227, green: 0.227, blue: 0.275) : Color(red: 0.906, green: 0.886, blue: 0.933)
        
        content(isDark)
            .padding(14)
            .dynamicTypeSize(...DynamicTypeSize.large)   // 기기 글자 크기 확대 시 위젯 레이아웃 깨짐 방지
            .containerBackground(for: .widget) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(bgColor)
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(borderColor, lineWidth: 1)
                }
            }
    }
}

// Compact Schedule 위젯 (SystemSmall - 2x1 컴팩트형)
struct CompactScheduleWidgetView: View {
    let entry: ScheduleEntry

    var body: some View {
        WidgetCardContainer(configuration: entry.configuration) { isDark in
            let accent = isDark ? Color(red: 0.702, green: 0.616, blue: 0.859) : Color(red: 0.545, green: 0.384, blue: 0.839)
            let subText = isDark ? Color(red: 0.627, green: 0.604, blue: 0.659) : Color(red: 0.420, green: 0.392, blue: 0.459)
            let primary = isDark ? Color(red: 0.953, green: 0.941, blue: 0.969) : Color(red: 0.133, green: 0.133, blue: 0.165)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(entry.compactDate)   // 공휴일 제외한 간결한 날짜 표시
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(headerColor(dayType: entry.todayDayType, isDark: isDark, accent: accent))
                        .lineLimit(1)
                    Spacer()
                    Text(entry.widgetCountText)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(subText)
                        .lineLimit(1)
                }

                if entry.compactItems.isEmpty {
                    Text(entry.widgetEmptyText)
                        .font(.system(size: 12))
                        .foregroundColor(primary)
                        .padding(.top, 2)
                } else {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(entry.compactItems, id: \.self) { item in
                            let isMore = item.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("+")
//                            Text(isMore ? item : "• \(item)")
                                Text(item)
                                .font(.system(size: 12.5))
                                .foregroundColor(isMore ? accent : primary)
                                .lineLimit(1)
                        }
                    }
                }
                Spacer(minLength: 0)
            }
        }
    }
}

struct CompactScheduleWidget: Widget {
    let kind: String = "CompactScheduleWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: ScheduleProvider()) { entry in
            CompactScheduleWidgetView(entry: entry)
        }
        .configurationDisplayName("Compact Schedule")
        .description("Quick view of today's schedules!")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

// Today's Schedule 위젯 (SystemMedium - 4x2 상세 목록형)
struct TodayScheduleWidgetView: View {
    let entry: ScheduleEntry

    var body: some View {
        WidgetCardContainer(configuration: entry.configuration) { isDark in
            let accent = isDark ? Color(red: 0.702, green: 0.616, blue: 0.859) : Color(red: 0.545, green: 0.384, blue: 0.839)
            let subText = isDark ? Color(red: 0.627, green: 0.604, blue: 0.659) : Color(red: 0.420, green: 0.392, blue: 0.459)
            let primary = isDark ? Color(red: 0.953, green: 0.941, blue: 0.969) : Color(red: 0.133, green: 0.133, blue: 0.165)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(entry.widgetDate)   // 날짜 + 공휴일 배지 표시
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(headerColor(dayType: entry.todayDayType, isDark: isDark, accent: accent))
                        .lineLimit(1)
                    Spacer()
                    Text(entry.widgetCountText)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(subText)
                        .lineLimit(1)
                }

                if entry.todayItems.isEmpty {
                    Text(entry.widgetEmptyText)                        .font(.system(size: 13))
                        .foregroundColor(primary)
                        .padding(.top, 4)
                } else {
                    VStack(alignment: .leading, spacing: 3) {
                        ForEach(entry.todayItems, id: \.self) { item in
                            let isMore = item.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("+")
//                            Text(isMore ? item : "• \(item)")
                            Text(item)
                                .font(.system(size: 12.5))
                                .foregroundColor(isMore ? accent : primary)
                                .lineLimit(1)
                        }
                    }
                }
                Spacer(minLength: 0)
            }
        }
    }
}

struct TodayScheduleWidget: Widget {
    let kind: String = "TodayScheduleWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: ScheduleProvider()) { entry in
            TodayScheduleWidgetView(entry: entry)
        }
        .configurationDisplayName("Today's Schedule")
        .description("List of today's schedules with location!")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}

// Weekly Schedule 위젯 (SystemLarge - 일~수 / 목~토 2단 분할)
struct WeeklyScheduleWidgetView: View {
    let entry: ScheduleEntry

    var body: some View {
        WidgetCardContainer(configuration: entry.configuration) { isDark in
            let accent = isDark ? Color(red: 0.702, green: 0.616, blue: 0.859) : Color(red: 0.545, green: 0.384, blue: 0.839)
            let subText = isDark ? Color(red: 0.627, green: 0.604, blue: 0.659) : Color(red: 0.420, green: 0.392, blue: 0.459)
            let primary = isDark ? Color(red: 0.953, green: 0.941, blue: 0.969) : Color(red: 0.133, green: 0.133, blue: 0.165)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(entry.weeklyRange)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(accent)
                        .lineLimit(1)
                    Spacer()
                    Text(entry.weeklyCountText)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(subText)
                        .lineLimit(1)
                }

                HStack(alignment: .top, spacing: 8) {
                    weeklyColumnView(
                        groups: entry.weeklyLeft,
                        emptyText: entry.weeklyEmptyLeft,
                        primary: primary,
                        accent: accent,
                        isDark: isDark
                    )

                    Rectangle()
                        .fill(accent.opacity(0.3))
                        .frame(width: 1)

                    weeklyColumnView(
                        groups: entry.weeklyRight,
                        emptyText: entry.weeklyEmptyRight,
                        primary: primary,
                        accent: accent,
                        isDark: isDark
                    )
                }
                Spacer(minLength: 0)
            }
        }
    }

    @ViewBuilder
    private func weeklyColumnView(groups: [String], emptyText: String, primary: Color, accent: Color, isDark: Bool) -> some View {
        if groups.isEmpty {
            Text(emptyText)
                .font(.system(size: 12))
                .foregroundColor(primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(Array(groups.enumerated()), id: \.offset) { _, group in
                    let lines = group.components(separatedBy: "\n")
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                            let trimmed = line.trimmingCharacters(in: .whitespaces)
                            let isMore = trimmed.hasPrefix("+")
                            if trimmed.hasPrefix("▸") {
                                let rest = String(trimmed.dropFirst())
                                let dateColor: Color = {
                                    if trimmed.contains("일 ") || trimmed.contains("Sun ") {
                                        return isDark ? Color(red: 1.0, green: 0.42, blue: 0.42) : Color(red: 1.0, green: 0.322, blue: 0.322)
                                    } else if trimmed.contains("토 ") || trimmed.contains("Sat ") {
                                        return isDark ? Color(red: 0.392, green: 0.710, blue: 0.965) : Color(red: 0.267, green: 0.541, blue: 1.0)
                                    }
                                    return primary
                                }()
                                (Text("▸").foregroundColor(accent) + Text(rest).foregroundColor(dateColor))
                                    .font(.system(size: 12))
                                    .lineLimit(1)
                            } else {
                                Text(line)
                                    .font(.system(size: 12))
                                    .foregroundColor(isMore ? accent : primary)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct WeeklyScheduleWidget: Widget {
    let kind: String = "WeeklyScheduleWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: ScheduleProvider()) { entry in
            WeeklyScheduleWidgetView(entry: entry)
        }
        .configurationDisplayName("Weekly Schedule")
        .description("Weekly schedules split into Sun-Wed and Thu-Sat!")
        .supportedFamilies([.systemLarge])
        .contentMarginsDisabled()
    }
}
