/// 版本模型

enum VersionStatus {
  draft,
  pending,
  approved,
  rejected,
  published,
  offline,
}

class AppletVersion {
  final String id;
  final String appletId;
  final String version;
  final String? description;
  final String status;
  final int size;
  final String? downloadUrl;
  final String? hash;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? publishedAt;

  const AppletVersion({
    required this.id,
    required this.appletId,
    required this.version,
    this.description,
    required this.status,
    required this.size,
    this.downloadUrl,
    this.hash,
    required this.createdAt,
    required this.updatedAt,
    this.publishedAt,
  });

  factory AppletVersion.fromJson(Map<String, dynamic> json) {
    return AppletVersion(
      id: json['id'] as String,
      appletId: json['appletId'] as String,
      version: json['version'] as String,
      description: json['description'] as String?,
      status: json['status'] as String? ?? 'draft',
      size: json['size'] as int? ?? 0,
      downloadUrl: json['downloadUrl'] as String?,
      hash: json['hash'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] as String? ?? DateTime.now().toIso8601String()),
      publishedAt: json['publishedAt'] != null
          ? DateTime.parse(json['publishedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'appletId': appletId,
      'version': version,
      'description': description,
      'status': status,
      'size': size,
      'downloadUrl': downloadUrl,
      'hash': hash,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'publishedAt': publishedAt?.toIso8601String(),
    };
  }

  AppletVersion copyWith({
    String? id,
    String? appletId,
    String? version,
    String? description,
    String? status,
    int? size,
    String? downloadUrl,
    String? hash,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? publishedAt,
  }) {
    return AppletVersion(
      id: id ?? this.id,
      appletId: appletId ?? this.appletId,
      version: version ?? this.version,
      description: description ?? this.description,
      status: status ?? this.status,
      size: size ?? this.size,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      hash: hash ?? this.hash,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      publishedAt: publishedAt ?? this.publishedAt,
    );
  }
}
