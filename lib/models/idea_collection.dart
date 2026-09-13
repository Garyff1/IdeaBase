class IdeaCollection {
  final String id;
  final String name;
  final String description;
  final int colorKey;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int sortOrder;

  const IdeaCollection({
    required this.id,
    required this.name,
    this.description = '',
    this.colorKey = 0,
    required this.createdAt,
    DateTime? updatedAt,
    this.sortOrder = 0,
  }) : updatedAt = updatedAt ?? createdAt;

  IdeaCollection copyWith({
    String? id,
    String? name,
    String? description,
    int? colorKey,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? sortOrder,
  }) {
    return IdeaCollection(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      colorKey: colorKey ?? this.colorKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'colorKey': colorKey,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'sortOrder': sortOrder,
      };

  factory IdeaCollection.fromJson(Map<String, dynamic> json) {
    final createdAt = DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
        DateTime.now();
    return IdeaCollection(
      id: (json['id'] ?? DateTime.now().microsecondsSinceEpoch).toString(),
      name: (json['name'] ?? '').toString().trim(),
      description: (json['description'] ?? '').toString().trim(),
      colorKey: int.tryParse(json['colorKey']?.toString() ?? '') ?? 0,
      createdAt: createdAt,
      updatedAt:
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? createdAt,
      sortOrder: int.tryParse(json['sortOrder']?.toString() ?? '') ?? 0,
    );
  }
}
