/// 小程序模型

enum AppletStatus {
  draft,
  pending,
  approved,
  rejected,
  offline,
}

class AppletInfo {
  final String id;
  final String name;
  final String version;
  final String icon;
  final String description;
  final String status;
  final String category;
  final int downloads;
  final double rating;
  final String developer;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AppletInfo({
    required this.id,
    required this.name,
    required this.version,
    required this.icon,
    required this.description,
    required this.status,
    required this.category,
    required this.downloads,
    required this.rating,
    required this.developer,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AppletInfo.fromJson(Map<String, dynamic> json) {
    return AppletInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      version: json['version'] as String? ?? '1.0.0',
      icon: json['icon'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? 'approved',
      category: json['category'] as String? ?? '工具',
      downloads: json['downloads'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      developer: json['developer'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] as String? ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'version': version,
      'icon': icon,
      'description': description,
      'status': status,
      'category': category,
      'downloads': downloads,
      'rating': rating,
      'developer': developer,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  AppletInfo copyWith({
    String? id,
    String? name,
    String? version,
    String? icon,
    String? description,
    String? status,
    String? category,
    int? downloads,
    double? rating,
    String? developer,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppletInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      version: version ?? this.version,
      icon: icon ?? this.icon,
      description: description ?? this.description,
      status: status ?? this.status,
      category: category ?? this.category,
      downloads: downloads ?? this.downloads,
      rating: rating ?? this.rating,
      developer: developer ?? this.developer,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class Category {
  final String id;
  final String name;
  final String icon;
  final int sortOrder;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.sortOrder,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? '',
      sortOrder: json['sortOrder'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'sortOrder': sortOrder,
    };
  }
}
