class User {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String role;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
  });

  bool get isManager => role == 'manager' || role == 'admin';
  bool get isAdmin => role == 'admin';

  String get fullName => '$firstName $lastName'.trim().isEmpty ? username : '$firstName $lastName';

  String get roleDisplay {
    if (role == 'admin') return 'Administrateur';
    if (role == 'manager') return 'Gestionnaire';
    return 'Employé';
  }

  factory User.fromJson(dynamic json) {
    if (json is! Map) {
      return User(
        id: 0,
        username: '',
        email: '',
        firstName: '',
        lastName: '',
        role: 'employee',
      );
    }
    final userRole = json['role']?.toString() ?? 'employee';
    return User(
      id: json['id'] ?? 0,
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      firstName: json['first_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      role: userRole,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'role': role,
    };
  }
}

class AuthResponse {
  final User user;
  final String token;

  AuthResponse({required this.user, required this.token});

  factory AuthResponse.fromJson(dynamic json) {
    final userData = json is Map ? json['user'] : json;
    final tokenData = json is Map ? json['token'] : '';

    if (userData is Map) {
      return AuthResponse(
        user: User.fromJson(userData),
        token: tokenData?.toString() ?? '',
      );
    }
    return AuthResponse(
      user: User(
        id: 0,
        username: '',
        email: '',
        firstName: '',
        lastName: '',
        role: 'employee',
      ),
      token: '',
    );
  }
}