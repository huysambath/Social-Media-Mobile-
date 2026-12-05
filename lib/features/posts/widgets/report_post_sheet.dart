import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Asks why the reader is reporting someone else's post.
/// Shows a thank you message once a reason is picked.
Future<void> showReportPostSheet(
  BuildContext context, {
  required int postId,
  required String authorName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (_) => ReportPostSheet(postId: postId, authorName: authorName),
  );
}

// The reasons a reader can pick from.
const reportReasons = <String>[
  'Spam or misleading',
  'Nudity or sexual content',
  'Hate speech or symbols',
  'Violence or dangerous behaviour',
  'False information',
  'Harassment or bullying',
  'Scam or fraud',
  'Something else',
];

class ReportPostSheet extends StatefulWidget {
  const ReportPostSheet({required this.postId, required this.authorName});

  final int postId;
  final String authorName;

  @override
  State<ReportPostSheet> createState() => _ReportPostSheetState();
}

class _ReportPostSheetState extends State<ReportPostSheet> {
  String? submittedReason;

  void selectReason(String reason) {
    setState(() {
      submittedReason = reason;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: Alignment.bottomCenter,
      heightFactor: submittedReason == null ? 0.7 : 0.42,
      child: Material(
        color: Colors.white,
        surfaceTintColor: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 22),
            child: submittedReason == null
                ? buildReasonPicker()
                : buildThankYou(),
          ),
        ),
      ),
    );
  }

  // The list of reasons.
  Widget buildReasonPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: _SheetHandle()),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Report post',
                style: TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Close report post',
              onPressed: () => Navigator.pop(context),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFF3F4F6),
                foregroundColor: const Color(0xFF111827),
                minimumSize: const Size.square(38),
              ),
              icon: const Icon(LucideIcons.x, size: 22),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Why are you reporting this post from ${widget.authorName}? '
          'Your report stays anonymous.',
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 15,
            height: 1.4,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        const Divider(height: 20, color: Color(0xFFE5E7EB)),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.zero,
            itemCount: reportReasons.length,
            separatorBuilder: (_, _) =>
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
            itemBuilder: (context, index) {
              final reason = reportReasons[index];

              return ListTile(
                onTap: () => selectReason(reason),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  reason,
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: const Icon(
                  LucideIcons.chevronRight,
                  size: 20,
                  color: Color(0xFF94A3B8),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Shown after a reason is picked.
  Widget buildThankYou() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: _SheetHandle()),
        const SizedBox(height: 26),
        const Center(
          child: CircleAvatar(
            radius: 30,
            backgroundColor: Color(0xFFDCFCE7),
            child: Icon(LucideIcons.check, size: 32, color: Color(0xFF16A34A)),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Thanks for letting us know',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF111827),
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'We received your report for "$submittedReason" and our team will '
          'review this post.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 15,
            height: 1.4,
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        SizedBox(
          height: 56,
          child: FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 53, 147, 254),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            child: const Text('Done'),
          ),
        ),
      ],
    );
  }
}

// The little grey handle at the top of the sheet.
class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 4,
      decoration: BoxDecoration(
        color: const Color(0xFFD6DEE9),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
