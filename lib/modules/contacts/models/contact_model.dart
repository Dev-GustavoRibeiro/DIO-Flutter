class ContactModel {
  final String? objectId;
  final String name;
  final String phone;
  final String email;
  final String imagePath;
  final String notes;

  ContactModel({
    this.objectId,
    required this.name,
    required this.phone,
    required this.email,
    required this.imagePath,
    required this.notes,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      objectId: json['objectId'] as String?,
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      imagePath: json['imagePath']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (objectId != null) 'objectId': objectId,
      'name': name,
      'phone': phone,
      'email': email,
      'imagePath': imagePath,
      'notes': notes,
    };
  }

  ContactModel copyWith({
    String? objectId,
    String? name,
    String? phone,
    String? email,
    String? imagePath,
    String? notes,
  }) {
    return ContactModel(
      objectId: objectId ?? this.objectId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      imagePath: imagePath ?? this.imagePath,
      notes: notes ?? this.notes,
    );
  }
}
