class ProfileUserModel {
  final String name;
  final String email;
  final String phone;
  final String address;
  final String imageUrl;

  ProfileUserModel({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'imageUrl': imageUrl,
    };
  }

  factory ProfileUserModel.fromJson(Map<String, dynamic> json) {
    return ProfileUserModel(
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
    );
  }
}
