class HnItem {
  final int id;
  final String? by;
  final String? title;
  final String? text;
  final String? url;
  final int? score;
  final int? time;
  final List<int> kids;
  final String? type;
  final int? descendants;
  final bool deleted;
  final bool dead;

  HnItem({
    required this.id,
    this.by,
    this.title,
    this.text,
    this.url,
    this.score,
    this.time,
    this.type,
    this.descendants,
    this.deleted = false,
    this.dead = false,
    List<int>? kids,
  }) : kids = kids ?? const [];

  factory HnItem.fromJson(Map<String, dynamic> json) {
    return HnItem(
      id: json['id'] ?? 0,
      by: json['by'] as String?,
      title: json['title'] as String?,
      text: json['text'] as String?,
      url: json['url'] as String?,
      score: json['score'] as int?,
      time: json['time'] as int?,
      type: json['type'] as String?,
      descendants: json['descendants'] as int?,
      deleted: json['deleted'] == true,
      dead: json['dead'] == true,
      kids: (json['kids'] as List?)?.map((e) => e as int).toList() ?? const [],
    );
  }

  bool get isComment => type == 'comment';
  bool get isStory => type == 'story';
}
