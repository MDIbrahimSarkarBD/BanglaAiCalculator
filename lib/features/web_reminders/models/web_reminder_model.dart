
class WebReminder {
  final String id;
  final String url;
  final String notes;
  final DateTime createdAt;

  WebReminder({
    required this.id,
    required this.url,
    this.notes = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'url': url,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WebReminder.fromMap(Map<String, dynamic> map) {
    return WebReminder(
      id: map['id'],
      url: map['url'],
      notes: map['notes'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
