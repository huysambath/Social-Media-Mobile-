import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_basic/core/constants/api_constants.dart';
import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/features/posts/models/comment.dart';
import 'package:flutter_basic/features/posts/models/post.dart';
import 'package:flutter_basic/features/posts/services/comment_service.dart';
import 'package:flutter_basic/core/services/image_upload_service.dart';
import 'package:flutter_basic/core/widgets/image_preview_dialog.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';
import 'package:flutter_basic/core/widgets/reaction_animation.dart';
import 'package:flutter_basic/core/widgets/reaction_picker.dart';
import 'package:flutter_basic/features/posts/widgets/post_menu_widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class PostCommentsSheet extends StatefulWidget {
  const PostCommentsSheet({
    required this.post,
    this.shareId,
    this.onCommentCountChanged,
  });

  final Post post;

  /// Set when the sheet belongs to a share. A share holds its own comments,
  /// so they are read and written on the share endpoints instead.
  final int? shareId;

  final ValueChanged<int>? onCommentCountChanged;

  @override
  State<PostCommentsSheet> createState() => _PostCommentsSheetState();
}

class _PostCommentsSheetState extends State<PostCommentsSheet> {
  final _commentService = CommentService();
  final _imageUploadService = ImageUploadService();
  final _imagePicker = ImagePicker();
  final _commentController = TextEditingController();
  final Set<int> _deletingCommentIds = {};
  final Map<int, String> _commentReactions = {};

  List<Comment> _comments = [];
  List<XFile> _selectedImages = [];
  int? _replyingToCommentId;
  String? _replyingToName;
  bool _isLoading = true;
  bool _isSending = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final shareId = widget.shareId;
      final comments = shareId == null
          ? await _commentService.fetchComments(widget.post.id)
          : await _commentService.fetchShareComments(shareId);
      if (!mounted) return;

      setState(() {
        _comments = comments;
        _isLoading = false;
      });

      widget.onCommentCountChanged?.call(comments.length);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load comments';
      });
    }
  }

  Future<void> _sendComment() async {
    final text = _commentController.text.trim();
    if ((text.isEmpty && _selectedImages.isEmpty) || _isSending) return;

    setState(() => _isSending = true);

    try {
      final imageUrls = <String>[];

      for (final image in _selectedImages) {
        final imageUrl = await _imageUploadService.uploadImage(
          fileName: image.name,
          filePath: image.path,
        );
        imageUrls.add(imageUrl);
      }

      final shareId = widget.shareId;

      if (shareId == null) {
        await _commentService.createComment(
          postId: widget.post.id,
          content: text,
          parentId: _replyingToCommentId,
          imageUrls: imageUrls,
        );
      } else {
        await _commentService.createShareComment(
          shareId: shareId,
          content: text,
          parentId: _replyingToCommentId,
          imageUrls: imageUrls,
        );
      }

      _commentController.clear();
      _selectedImages = [];
      _replyingToCommentId = null;
      _replyingToName = null;
      await _loadComments();
    } catch (_) {
      if (mounted) _showError('Could not send comment');
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _pickImages() async {
    final images = await _imagePicker.pickMultiImage(imageQuality: 80);
    if (images.isEmpty || !mounted) return;

    setState(() => _selectedImages.addAll(images));
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
  }

  void _startReply(Comment comment, String displayName) {
    setState(() {
      _replyingToCommentId = comment.id;
      _replyingToName = displayName;
    });
  }

  void _cancelReply() {
    setState(() {
      _replyingToCommentId = null;
      _replyingToName = null;
    });
  }

  void _toggleCommentLike(int commentId) {
    setState(() {
      if (_commentReactions.containsKey(commentId)) {
        _commentReactions.remove(commentId);
      } else {
        _commentReactions[commentId] = 'like';
      }
    });
  }

  Future<void> _chooseCommentReaction(
    BuildContext context,
    int commentId,
  ) async {
    final reaction = await showReactionPicker(
      context,
      selectedValue: _commentReactions[commentId] ?? '',
    );
    if (reaction == null || !mounted) return;

    setState(() => _commentReactions[commentId] = reaction.value);
  }

  Future<void> _deleteComment(Comment comment) async {
    if (_deletingCommentIds.contains(comment.id)) return;

    setState(() => _deletingCommentIds.add(comment.id));

    try {
      if (widget.shareId == null) {
        await _commentService.deleteComment(comment.id);
      } else {
        await _commentService.deleteShareComment(comment.id);
      }
      await _loadComments();
    } catch (_) {
      if (mounted) _showError('Could not delete comment');
    } finally {
      if (mounted) {
        setState(() => _deletingCommentIds.remove(comment.id));
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF7FAFF),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          const _CommentsHeader(),
          Expanded(child: _buildCommentList()),
          _CommentInput(
            controller: _commentController,
            selectedImages: _selectedImages,
            replyTarget: _replyingToName,
            isSending: _isSending,
            onPickImages: _pickImages,
            onRemoveImage: _removeImage,
            onCancelReply: _cancelReply,
            onSend: _sendComment,
          ),
        ],
      ),
    );
  }

  Widget _buildCommentList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.redAccent),
            ),
            TextButton(onPressed: _loadComments, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_comments.isEmpty) {
      return const Center(child: Text('No comments yet.'));
    }

    final auth = context.watch<AuthProvider>();
    final displayedComments = _orderedComments();
    final commentsById = {for (final comment in _comments) comment.id: comment};

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: displayedComments.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final comment = displayedComments[index];
        final isCurrentUser = _isCurrentUserComment(comment, auth);
        final displayName = _displayNameFor(comment, auth);
        final parent = commentsById[comment.parentId];
        final replyTargetName = parent == null
            ? null
            : _displayNameFor(parent, auth);

        return _CommentItem(
          comment: comment,
          displayName: displayName,
          replyTargetName: replyTargetName,
          profileImage: isCurrentUser
              ? auth.profileImage
              : comment.profileImage,
          initials: isCurrentUser ? auth.initials : comment.initials,
          isReply: comment.parentId != null,
          reactionValue: _commentReactions[comment.id],
          canDelete: isCurrentUser,
          isDeleting: _deletingCommentIds.contains(comment.id),
          onLike: () => _toggleCommentLike(comment.id),
          onLongPressLike: (context) =>
              _chooseCommentReaction(context, comment.id),
          onReply: () => _startReply(comment, displayName),
          onDelete: () => _deleteComment(comment),
        );
      },
    );
  }

  List<Comment> _orderedComments() {
    final result = <Comment>[];
    final visitedIds = <int>{};
    final commentIds = <int>{};
    final commentsByParentId = <int?, List<Comment>>{};

    for (final comment in _comments) {
      commentIds.add(comment.id);
    }

    for (final comment in _comments) {
      final hasParent =
          comment.parentId != null && commentIds.contains(comment.parentId);
      int? parentId;
      if (hasParent) parentId = comment.parentId;

      if (!commentsByParentId.containsKey(parentId)) {
        commentsByParentId[parentId] = [];
      }
      commentsByParentId[parentId]!.add(comment);
    }

    void addCommentAndReplies(Comment comment) {
      if (!visitedIds.add(comment.id)) return;

      result.add(comment);
      for (final reply in commentsByParentId[comment.id] ?? const []) {
        addCommentAndReplies(reply);
      }
    }

    for (final comment in commentsByParentId[null] ?? const []) {
      addCommentAndReplies(comment);
    }

    // Keep malformed or circular API data visible instead of dropping comments.
    for (final comment in _comments) {
      addCommentAndReplies(comment);
    }

    return result;
  }

  String _displayNameFor(Comment comment, AuthProvider auth) {
    if (_isCurrentUserComment(comment, auth)) return auth.displayName;
    return comment.displayName;
  }

  bool _isCurrentUserComment(Comment comment, AuthProvider auth) {
    if (auth.userId != null && comment.userId == auth.userId) return true;

    final commentUserName = comment.userName.trim().toLowerCase();
    final loggedInUserName = auth.userName?.trim().toLowerCase() ?? '';
    return commentUserName.isNotEmpty && commentUserName == loggedInUserName;
  }
}

class _CommentsHeader extends StatelessWidget {
  const _CommentsHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5EAF3))),
      ),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFD6DEE9),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.only(left: 50),
                    child: Text(
                      'Comments',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(LucideIcons.x),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CommentItem extends StatelessWidget {
  const _CommentItem({
    required this.comment,
    required this.displayName,
    required this.replyTargetName,
    required this.profileImage,
    required this.initials,
    required this.isReply,
    required this.reactionValue,
    required this.canDelete,
    required this.isDeleting,
    required this.onLike,
    required this.onLongPressLike,
    required this.onReply,
    required this.onDelete,
  });

  final Comment comment;
  final String displayName;
  final String? replyTargetName;
  final String? profileImage;
  final String initials;
  final bool isReply;
  final String? reactionValue;
  final bool canDelete;
  final bool isDeleting;
  final VoidCallback onLike;
  final ValueChanged<BuildContext> onLongPressLike;
  final VoidCallback onReply;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final reaction = reactionValue == null
        ? null
        : findReaction(reactionValue!);

    return Padding(
      padding: EdgeInsets.only(left: isReply ? 50 : 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserProfileAvatar(
            radius: 18,
            profileImage: profileImage,
            initials: initials,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              // Only 4px on the right so the "..." can sit at the edge.
              // Text below gets its own right padding to stay inset.
              padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5EAF3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // One Expanded soaks up all the free space, so the
                      // "..." lands hard against the right side.
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              comment.timeAgo,
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (canDelete)
                        Transform.translate(
                          offset: const Offset(0, -4),
                          child: SizedBox(
                            width: 24,
                            height: 20,
                            child: IconButton(
                              tooltip: 'Comment options',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              visualDensity: VisualDensity.compact,
                              onPressed: isDeleting
                                  ? null
                                  : () => _openOptions(context),
                              icon: isDeleting
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(
                                      LucideIcons.moreHorizontal,
                                      size: 18,
                                      color: Color(0xFF94A3B8),
                                    ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (replyTargetName != null ||
                      comment.content.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Text.rich(
                        TextSpan(
                          style: const TextStyle(
                            color: Color(0xFF334155),
                            height: 1.4,
                          ),
                          children: [
                            if (replyTargetName != null)
                              TextSpan(
                                text: replyTargetName,
                                style: const TextStyle(
                                  color: Color.fromARGB(255, 80, 134, 250),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            if (replyTargetName != null &&
                                comment.content.isNotEmpty)
                              const TextSpan(text: ' '),
                            if (comment.content.isNotEmpty)
                              TextSpan(text: comment.content),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (comment.images.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _CommentImages(images: comment.images),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _CommentReactionButton(
                        reaction: reaction,
                        isActive: reaction != null,
                        onTap: onLike,
                        onLongPress: onLongPressLike,
                      ),
                      const SizedBox(width: 18),
                      TextButton(
                        onPressed: onReply,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Reply',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Slides up the options, then asks to confirm before deleting.
  Future<void> _openOptions(BuildContext context) async {
    final action = await showPostOptionsSheet(
      context: context,
      options: const [
        PostSheetOption(
          icon: LucideIcons.trash2,
          text: 'Delete comment',
          value: 'delete',
          color: Color(0xFFDC2626),
        ),
      ],
    );

    if (action != 'delete' || !context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) {
        return DeleteConfirmDialog(
          message: 'Are you sure you want to remove this comment?',
          onCancel: () => Navigator.pop(dialogContext, false),
          onDelete: () => Navigator.pop(dialogContext, true),
        );
      },
    );

    if (confirmed == true) onDelete();
  }
}

class _CommentReactionButton extends StatelessWidget {
  const _CommentReactionButton({
    required this.reaction,
    required this.isActive,
    required this.onTap,
    required this.onLongPress,
  });

  final ReactionOption? reaction;
  final bool isActive;
  final VoidCallback onTap;
  final ValueChanged<BuildContext> onLongPress;

  @override
  Widget build(BuildContext context) {
    final color = reaction?.color ?? const Color(0xFF64748B);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: () => onLongPress(context),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (reaction != null)
                ReactionAnimation(
                  assetPath: reaction!.assetPath,
                  width: 20,
                  height: 20,
                  fit: BoxFit.contain,
                )
              else
                Icon(LucideIcons.heart, size: 17, color: color),
              const SizedBox(width: 4),
              Text(
                isActive ? '1' : '0',
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommentImages extends StatelessWidget {
  const _CommentImages({required this.images});

  final List<CommentImage> images;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 74,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => showImagePreview(
              context,
              imageUrls: [for (final image in images) image.imageUrl],
              initialIndex: index,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                ApiConstants.mediaUrl(images[index].imageUrl),
                width: 74,
                height: 74,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 74,
                    height: 74,
                    color: const Color(0xFFE5E7EB),
                    child: const Icon(LucideIcons.imageOff),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CommentInput extends StatelessWidget {
  const _CommentInput({
    required this.controller,
    required this.selectedImages,
    required this.replyTarget,
    required this.isSending,
    required this.onPickImages,
    required this.onRemoveImage,
    required this.onCancelReply,
    required this.onSend,
  });

  final TextEditingController controller;
  final List<XFile> selectedImages;
  final String? replyTarget;
  final bool isSending;
  final VoidCallback onPickImages;
  final ValueChanged<int> onRemoveImage;
  final VoidCallback onCancelReply;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (replyTarget != null) ...[
                Row(
                  children: [
                    Expanded(child: Text('Replying to $replyTarget')),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: onCancelReply,
                      icon: const Icon(LucideIcons.x, size: 16),
                    ),
                  ],
                ),
              ],
              if (selectedImages.isNotEmpty) ...[
                SizedBox(
                  height: 64,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: selectedImages.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              File(selectedImages[index].path),
                              width: 64,
                              height: 64,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 2,
                            right: 2,
                            child: InkWell(
                              onTap: isSending
                                  ? null
                                  : () => onRemoveImage(index),
                              child: const CircleAvatar(
                                radius: 10,
                                backgroundColor: Colors.black54,
                                child: Icon(
                                  LucideIcons.x,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  const LoggedInUserAvatar(radius: 18),
                  IconButton(
                    onPressed: isSending ? null : onPickImages,
                    icon: const Icon(
                      LucideIcons.image,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      minLines: 1,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: replyTarget == null
                            ? 'Write a comment...'
                            : 'Write a reply...',
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: isSending ? null : onSend,
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFF93C5FD),
                      disabledForegroundColor: Colors.white,
                    ),
                    icon: isSending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(LucideIcons.send, size: 18),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
