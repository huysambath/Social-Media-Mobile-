String? requiredText(String? value, String message) {
  if (value == null || value.trim().isEmpty) return message;
  return null;
}

String? validateEmail(String? value) {
  final requiredError = requiredText(value, 'Email is required');
  if (requiredError != null) return requiredError;

  if (!value!.contains('@')) return 'Invalid email';
  return null;
}

String? validatePassword(String? value) {
  final requiredError = requiredText(value, 'Password is required');
  if (requiredError != null) return requiredError;

  if (value!.length < 6) return 'At least 6 characters';
  return null;
}
