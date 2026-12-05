String buildDisplayName({
  String? firstName,
  String? lastName,
  String? userName,
  String fallback = 'User',
}) {
  final fullName = '${firstName ?? ''} ${lastName ?? ''}'.trim();
  if (fullName.isNotEmpty) return fullName;

  final trimmedUserName = userName?.trim() ?? '';
  if (trimmedUserName.isNotEmpty) return trimmedUserName;
  return fallback;
}

String buildInitials({String? firstName, String? lastName, String? userName}) {
  final first = firstName?.trim() ?? '';
  final last = lastName?.trim() ?? '';
  final user = userName?.trim() ?? '';

  if (first.isNotEmpty && last.isNotEmpty) {
    return '${first[0]}${last[0]}'.toUpperCase();
  }
  if (first.isNotEmpty) return first[0].toUpperCase();
  if (user.isNotEmpty) return user[0].toUpperCase();
  return 'U';
}
