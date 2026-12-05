class SaveCreateRequest {
  const SaveCreateRequest({required this.postId});

  final int postId;

  Map<String, dynamic> toJson() {
    return {'post_id': postId};
  }
}
