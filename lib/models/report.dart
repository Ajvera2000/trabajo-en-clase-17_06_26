class ReportItem {
  final int? id;
  final String title;
  final String summary;
  final String source;
  final bool synced;
  final DateTime createdAt;

  ReportItem({
    this.id,
    required this.title,
    required this.summary,
    required this.source,
    required this.synced,
    required this.createdAt,
  });

  ReportItem copyWith({
    int? id,
    String? title,
    String? summary,
    String? source,
    bool? synced,
    DateTime? createdAt,
  }) {
    return ReportItem(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      source: source ?? this.source,
      synced: synced ?? this.synced,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'source': source,
      'synced': synced ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ReportItem.fromMap(Map<String, dynamic> map) {
    return ReportItem(
      id: map['id'] as int?,
      title: map['title'] as String,
      summary: map['summary'] as String,
      source: map['source'] as String,
      synced: (map['synced'] as int) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
