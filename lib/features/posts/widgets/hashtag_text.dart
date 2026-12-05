import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const hashtagColor = Color(0xFF2563EB);

final RegExp _wordPattern = RegExp(r'\S+|\s+');
final RegExp _urlPattern = RegExp(
  r'^(https?:\/\/|www\.)[^\s]+$',
  caseSensitive: false,
);

List<TextSpan> buildHashtagTextSpans(
  String text, {
  required TextStyle normalStyle,
  bool linkify = false,
}) {
  return [
    for (final match in _wordPattern.allMatches(text))
      _buildSpan(match.group(0)!, normalStyle, linkify),
  ];
}

TextSpan _buildSpan(String word, TextStyle normalStyle, bool linkify) {
  if (word.startsWith('#')) {
    return TextSpan(
      text: word,
      style: normalStyle.copyWith(color: hashtagColor),
    );
  }

  if (_urlPattern.hasMatch(word)) {
    final style = normalStyle.copyWith(
      color: hashtagColor,
      decoration: TextDecoration.underline,
    );

    if (!linkify) return TextSpan(text: word, style: style);

    return TextSpan(
      text: word,
      style: style,
      recognizer: TapGestureRecognizer()..onTap = () => openLink(word),
    );
  }

  return TextSpan(text: word, style: normalStyle);
}

/// Opens a link typed as plain text (e.g. "example.com" with no scheme).
Future<void> openLink(String url) async {
  final normalized =
      url.startsWith(RegExp(r'https?:\/\/', caseSensitive: false))
      ? url
      : 'https://$url';

  final uri = Uri.tryParse(normalized);
  if (uri == null) return;

  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

class HashtagTextEditingController extends TextEditingController {
  HashtagTextEditingController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final normalStyle = style ?? const TextStyle();
    return TextSpan(
      style: normalStyle,
      children: buildHashtagTextSpans(text, normalStyle: normalStyle),
    );
  }
}
