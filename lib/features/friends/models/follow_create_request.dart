class FollowCreateRequest {
  const FollowCreateRequest({required this.followingId});

  final int followingId;

  Map<String, dynamic> toJson() {
    return {'following_id': followingId};
  }
}
