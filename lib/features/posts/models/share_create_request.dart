class ShareCreateRequest {
  const ShareCreateRequest({required this.caption});

  final String caption;

  Map<String, dynamic> toJson() {
    return {'caption': caption.trim()};
  }
}
