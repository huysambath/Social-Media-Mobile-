class PostUpdateRequest {
  const PostUpdateRequest({required this.content, this.media = const []});

  final String content;
  final List<PostUpdateMediaRequest> media;

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'media': media.map((item) => item.toJson()).toList(),
    };
  }
}

class PostUpdateMediaRequest {
  const PostUpdateMediaRequest({
    required this.mediaUrl,
    required this.mediaType,
    required this.order,
  });

  final String mediaUrl;
  final String mediaType;
  final int order;

  Map<String, dynamic> toJson() {
    return {'media_url': mediaUrl, 'media_type': mediaType, 'order': order};
  }
}
