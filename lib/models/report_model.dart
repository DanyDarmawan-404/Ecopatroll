class ReportModel {
  final int? id;
  final String title;
  final String description;
  final String photoPath;
  final double latitude;
  final double longitude;
  final String status; // "Pending" or "Selesai"
  final String? workNotes; // notes when finished
  final String? afterPhotoPath; // photo after finished

  ReportModel({
    this.id,
    required this.title,
    required this.description,
    required this.photoPath,
    required this.latitude,
    required this.longitude,
    this.status = "Pending",
    this.workNotes,
    this.afterPhotoPath,
  });

  ReportModel copyWith({
    int? id,
    String? title,
    String? description,
    String? photoPath,
    double? latitude,
    double? longitude,
    String? status,
    String? workNotes,
    String? afterPhotoPath,
  }) {
    return ReportModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      photoPath: photoPath ?? this.photoPath,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      status: status ?? this.status,
      workNotes: workNotes ?? this.workNotes,
      afterPhotoPath: afterPhotoPath ?? this.afterPhotoPath,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'photoPath': photoPath,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'workNotes': workNotes,
      'afterPhotoPath': afterPhotoPath,
    };
  }

  factory ReportModel.fromMap(Map<String, dynamic> map) {
    return ReportModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      photoPath: map['photoPath'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      status: map['status'] as String,
      workNotes: map['workNotes'] as String?,
      afterPhotoPath: map['afterPhotoPath'] as String?,
    );
  }
}
