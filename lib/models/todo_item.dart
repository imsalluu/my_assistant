class TodoItem {
  final String id;
  final String title;
  final String category;
  final DateTime date;
  String remark;
  bool isCompleted;

  TodoItem({
    required this.id,
    required this.title,
    required this.category,
    DateTime? date,
    this.remark = '',
    this.isCompleted = false,
  }) : date = date ?? DateTime.now();

  factory TodoItem.fromJson(Map<String, dynamic> json) => TodoItem(
        id: json['id'],
        title: json['title'],
        category: json['category'],
        date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
        remark: json['remark'] ?? '',
        isCompleted: json['isCompleted'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'date': date.toIso8601String(),
        'remark': remark,
        'isCompleted': isCompleted,
      };
}
