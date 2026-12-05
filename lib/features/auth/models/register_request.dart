class RegisterRequest {
  const RegisterRequest({
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.password,
  });

  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String password;

  Map<String, dynamic> toJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'user_name': username,
      'email': email,
      'password': password,
    };
  }
}
