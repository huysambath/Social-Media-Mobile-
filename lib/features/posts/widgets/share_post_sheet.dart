import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/features/posts/providers/post_provider.dart';

Future<void> showSharePostSheet(
  BuildContext context, {
  required int postId,
  int? shareId,
  String initialCaption = '',
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (context) => SharePostSheet(
      postId: postId,
      shareId: shareId,
      initialCaption: initialCaption,
    ),
  );
}

class SharePostSheet extends StatefulWidget {
  const SharePostSheet({
    required this.postId,
    this.shareId,
    this.initialCaption = '',
  });

  final int postId;

  /// Editing an existing share instead of creating a new one.
  final int? shareId;
  final String initialCaption;

  bool get isEditing => shareId != null;

  @override
  State<SharePostSheet> createState() => _SharePostSheetState();
}

class _SharePostSheetState extends State<SharePostSheet> {
  late final _captionController = TextEditingController(
    text: widget.initialCaption,
  );
  String? _errorText;

  Future<void> _submit() async {
    setState(() => _errorText = null);

    final postProvider = context.read<PostProvider>();
    final success = widget.isEditing
        ? await postProvider.updateShareCaption(
            widget.shareId!,
            _captionController.text,
          )
        : await postProvider.sharePost(widget.postId, _captionController.text);
    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _errorText = widget.isEditing
          ? 'Could not update this share. Please try again.'
          : 'Could not share this post. Please try again.';
    });
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    final postProvider = context.watch<PostProvider>();
    final isSharing = widget.isEditing
        ? postProvider.isShareEditing(widget.shareId!)
        : postProvider.isPostSharing(widget.postId);

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: FractionallySizedBox(
        alignment: Alignment.bottomCenter,
        heightFactor: 0.45,
        child: Material(
          color: Colors.white,
          surfaceTintColor: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: _SheetHandle()),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.isEditing ? 'Edit share' : 'Share post',
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close share post',
                        onPressed: isSharing
                            ? null
                            : () => Navigator.pop(context),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFFF3F4F6),
                          foregroundColor: const Color(0xFF111827),
                          minimumSize: const Size.square(38),
                        ),
                        icon: const Icon(LucideIcons.x, size: 22),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Write something about this post...',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: TextField(
                      controller: _captionController,
                      autofocus: true,
                      expands: true,
                      minLines: null,
                      maxLines: null,
                      maxLength: 280,
                      textAlignVertical: TextAlignVertical.top,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(
                        color: Color(0xFF111827),
                        fontSize: 15,
                        height: 1.4,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        counterStyle: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 16,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(
                          16,
                          16,
                          16,
                          12,
                        ),
                        border: _inputBorder(),
                        enabledBorder: _inputBorder(),
                        focusedBorder: _inputBorder(
                          color: const Color.fromARGB(255, 209, 209, 209),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  if (_errorText != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _errorText!,
                      style: const TextStyle(
                        color: Color(0xFFDC2626),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 56,
                    child: FilledButton(
                      onPressed: isSharing ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color.fromARGB(
                          255,
                          53,
                          147,
                          254,
                        ),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      child: isSharing
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.4,
                              ),
                            )
                          : Text(widget.isEditing ? 'Save' : 'Next'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _inputBorder({
    Color color = const Color(0xFFCBD5E1),
    double width = 1,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 5,
      decoration: BoxDecoration(
        color: const Color(0xFFCBD5E1),
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}
