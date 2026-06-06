class Contact {
  final int? id;
  final String name;
  final String address;
  final String phone;
  final String email;
  final String? photo;

  Contact({
    this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.email,
    this.photo,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'email': email,
      'photo': photo,
    };
  }

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'],
      name: map['name'],
      address: map['address'],
      phone: map['phone'],
      email: map['email'],
      photo: map['photo'],
    );
  }

  Contact copyWith({
    int? id,
    String? name,
    String? address,
    String? phone,
    String? email,
    String? photo,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      photo: photo ?? this.photo,
    );
  }
}