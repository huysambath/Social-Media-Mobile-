// These helpers safely read values returned by the backend.
Map<String, dynamic> readMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  return const {};
}

List<dynamic> readList(dynamic value) {
  if (value is List) return value;
  return const [];
}

// Returns a nested map such as "data" or "user" when it exists.
Map<String, dynamic> readChildMapOrSelf(
  Map<String, dynamic> source,
  String key,
) {
  final child = source[key];
  if (child is Map<String, dynamic>) return child;
  return source;
}

int readInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

int? readNullableInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

String readString(dynamic value, {String fallback = ''}) {
  if (value is String) return value;
  return fallback;
}

String? readNullableString(dynamic value) {
  if (value is String) return value;
  return null;
}

bool readBool(dynamic value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is num) return value != 0;

  if (value is String) {
    final normalizedValue = value.trim().toLowerCase();
    if (normalizedValue == 'true' || normalizedValue == '1') return true;
    if (normalizedValue == 'false' || normalizedValue == '0') return false;
  }

  return fallback;
}
