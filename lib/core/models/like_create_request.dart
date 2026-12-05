class LikeCreateRequest {
  const LikeCreateRequest({
    required this.targetId,
    required this.targetType,
    required this.reactionType,
  });

  final int targetId;
  final String targetType;
  final String reactionType;

  Map<String, dynamic> toJson() {
    return {
      'target_id': targetId,
      'target_type': targetType,
      'reaction_type': reactionType,
    };
  }
}
