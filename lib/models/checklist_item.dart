class ScheduleChecklistItem {
  final String title;
  final bool isDone;

  const ScheduleChecklistItem({
    required this.title,
    this.isDone = false,
  });

  factory ScheduleChecklistItem.fromMap(Map<String, dynamic> map) {
    return ScheduleChecklistItem(
      title: (map['title'] ?? '').toString(),
      isDone: map['isDone'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'isDone': isDone,
  };

  ScheduleChecklistItem copyWith({String? title, bool? isDone}) {
    return ScheduleChecklistItem(
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }
}