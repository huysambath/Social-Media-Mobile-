class PostCreateRequest {
  const PostCreateRequest({required this.content, this.media = const []});

  final String content;
  final List<PostMediaRequest> media;

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'media': media.map((item) => item.toJson()).toList(),
    };
  }
}

class PostMediaRequest {
  const PostMediaRequest({required this.mediaUrl, required this.mediaType});

  final String mediaUrl;
  final String mediaType;

  Map<String, dynamic> toJson() {
    return {'media_url': mediaUrl, 'media_type': mediaType};
  }
}
