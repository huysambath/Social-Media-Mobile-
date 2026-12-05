class StoryCreateRequest {
  const StoryCreateRequest({
    required this.mediaUrl,
    required this.mediaType,
    this.caption,
  });

  final String mediaUrl;
  final String mediaType;
  final String? caption;

  Map<String, dynamic> toJson() {
    return {'media_url': mediaUrl, 'media_type': mediaType, 'caption': caption};
  }
}
