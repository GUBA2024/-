class UserModel {
  final int id;
  final String name;
  final String email;
  final String role;
  final LawyerProfileModel? profile;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.profile,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String? ?? 'lawyer',
      profile: json['profile'] != null
          ? LawyerProfileModel.fromJson(json['profile'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'profile': profile?.toJson(),
      };

  bool get isAdmin => role == 'admin';
}

class LawyerProfileModel {
  final int? id;
  final int? userId;
  final String? city;
  final String? bio;
  final int? yearsExperience;
  final String? phone;
  final String? whatsapp;
  final bool showContactAfterAccept;

  const LawyerProfileModel({
    this.id,
    this.userId,
    this.city,
    this.bio,
    this.yearsExperience,
    this.phone,
    this.whatsapp,
    this.showContactAfterAccept = true,
  });

  factory LawyerProfileModel.fromJson(Map<String, dynamic> json) {
    return LawyerProfileModel(
      id: json['id'] as int?,
      userId: json['user_id'] as int?,
      city: json['city'] as String?,
      bio: json['bio'] as String?,
      yearsExperience: json['years_experience'] as int?,
      phone: json['phone'] as String?,
      whatsapp: json['whatsapp'] as String?,
      showContactAfterAccept: json['show_contact_after_accept'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'city': city,
        'bio': bio,
        'years_experience': yearsExperience,
        'phone': phone,
        'whatsapp': whatsapp,
        'show_contact_after_accept': showContactAfterAccept,
      };
}
