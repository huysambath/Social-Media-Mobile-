DateTime? parseServerDate(dynamic value) {
  if (value is! String) return null;

  // The backend marks Cambodia-local values with "Z" even though they are not UTC.
  final localTimeText = value.endsWith('Z')
      ? value.substring(0, value.length - 1)
      : value;

  return DateTime.tryParse(localTimeText);
}

String formatTimeAgo(DateTime? date, {DateTime? now}) {
  if (date == null) return 'Recently';

  final difference = (now ?? DateTime.now()).difference(date.toLocal());

  if (difference.isNegative || difference.inSeconds < 60) return 'Just now';
  if (difference.inMinutes < 60) return '${difference.inMinutes}m';
  if (difference.inHours < 24) return '${difference.inHours}h';
  if (difference.inDays < 7) return '${difference.inDays}d';
  if (difference.inDays < 30) return '${difference.inDays ~/ 7}w';
  if (difference.inDays < 365) return '${difference.inDays ~/ 30}mo';
  return '${difference.inDays ~/ 365}y';
}

int compareNewestFirst({
  required DateTime? firstDate,
  required DateTime? secondDate,
  required int firstId,
  required int secondId,
}) {
  if (firstDate != null && secondDate != null) {
    final dateOrder = secondDate.compareTo(firstDate);
    if (dateOrder != 0) return dateOrder;
  } else if (firstDate != null) {
    return -1;
  } else if (secondDate != null) {
    return 1;
  }

  return secondId.compareTo(firstId);
}
