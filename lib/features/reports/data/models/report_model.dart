class ReportModel {
  final String id;
  final String userId;
  final String type; // 'lost' atau 'found'
  final String title;
  final String category;
  final String description;
  final String campusLocation;
  final DateTime incidentDate;
  final String imageUrl;
  final String contactPhone;
  final String status; // 'active' atau 'completed'
  final DateTime createdAt;
  final DateTime updatedAt;

  const ReportModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.category,
    required this.description,
    required this.campusLocation,
    required this.incidentDate,
    required this.imageUrl,
    required this.contactPhone,
    this.status = 'active',
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isLost => type == 'lost';
  bool get isFound => type == 'found';
  bool get isCompleted => status == 'completed';

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      type: json['type'] as String? ?? 'lost',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? 'Lainnya',
      description: json['description'] as String? ?? '',
      campusLocation: json['campus_location'] as String? ?? '',
      incidentDate: json['incident_date'] != null
          ? DateTime.tryParse(json['incident_date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      imageUrl: json['image_url'] as String? ?? '',
      contactPhone: json['contact_phone'] as String? ?? '',
      status: json['status'] as String? ?? 'active',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'title': title,
      'category': category,
      'description': description,
      'campus_location': campusLocation,
      'incident_date': incidentDate.toIso8601String(),
      'image_url': imageUrl,
      'contact_phone': contactPhone,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ReportModel copyWith({
    String? id,
    String? userId,
    String? type,
    String? title,
    String? category,
    String? description,
    String? campusLocation,
    DateTime? incidentDate,
    String? imageUrl,
    String? contactPhone,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReportModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      campusLocation: campusLocation ?? this.campusLocation,
      incidentDate: incidentDate ?? this.incidentDate,
      imageUrl: imageUrl ?? this.imageUrl,
      contactPhone: contactPhone ?? this.contactPhone,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
