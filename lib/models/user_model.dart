class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.address,
    required this.phone,
    required this.website,
    required this.company,
  });

  final int id;
  final String name;
  final String username;
  final String email;
  final Address address;
  final String phone;
  final String website;
  final Company company;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final addressJson = json['address'];
    final companyJson = json['company'];

    if (json['id'] is! int ||
        json['name'] is! String ||
        json['username'] is! String ||
        json['email'] is! String ||
        json['phone'] is! String ||
        json['website'] is! String ||
        addressJson is! Map<String, dynamic> ||
        companyJson is! Map<String, dynamic>) {
      throw const FormatException('Invalid user data format received from API.');
    }

    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      address: Address.fromJson(addressJson),
      phone: json['phone'] as String,
      website: json['website'] as String,
      company: Company.fromJson(companyJson),
    );
  }


  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class Address {
  const Address({
    required this.street,
    required this.suite,
    required this.city,
    required this.zipcode,
  });

  final String street;
  final String suite;
  final String city;
  final String zipcode;

  factory Address.fromJson(Map<String, dynamic> json) {
    if (json['street'] is! String ||
        json['suite'] is! String ||
        json['city'] is! String ||
        json['zipcode'] is! String) {
      throw const FormatException(
        'Invalid address data format received from API.',
      );
    }

    return Address(
      street: json['street'] as String,
      suite: json['suite'] as String,
      city: json['city'] as String,
      zipcode: json['zipcode'] as String,
    );
  }

  String get formattedAddress => '$street, $suite, $city - $zipcode';
}

class Company {
  const Company({
    required this.name,
    this.catchPhrase = '',
    this.bs = '',
  });

  final String name;
  final String catchPhrase;
  final String bs;

  factory Company.fromJson(Map<String, dynamic> json) {
    if (json['name'] is! String) {
      throw const FormatException(
        'Invalid company data format received from API.',
      );
    }

    return Company(
      name: json['name'] as String,
      catchPhrase: json['catchPhrase'] is String
          ? json['catchPhrase'] as String
          : '',
      bs: json['bs'] is String ? json['bs'] as String : '',
    );
  }
}
