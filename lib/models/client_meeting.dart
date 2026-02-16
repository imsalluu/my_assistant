class ClientMeeting {
  final String id;
  final DateTime date;
  final String clientName;
  final String clientType; // e.g., 'New', 'Old'
  final String remark;
  final List<String> participants;

  ClientMeeting({
    required this.id,
    required this.date,
    required this.clientName,
    required this.clientType,
    required this.remark,
    this.participants = const [],
  });

  factory ClientMeeting.fromJson(Map<String, dynamic> json) => ClientMeeting(
        id: json['id'],
        date: DateTime.parse(json['date']),
        clientName: json['clientName'],
        clientType: json['clientType'],
        remark: json['remark'] ?? '',
        participants: List<String>.from(json['participants'] ?? []),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'clientName': clientName,
        'clientType': clientType,
        'remark': remark,
        'participants': participants,
      };
}
