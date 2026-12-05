import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/features/courses/models/course.dart';
import 'package:flutter_basic/features/courses/providers/enrollment_provider.dart';
import 'package:flutter_basic/features/courses/widgets/payment_method_sheet.dart';

const _blue = Color(0xFF1682F8);
const _borderColor = Color(0xFFD0D5DD);

/// "Confirm your purchase", the mobile version of the web checkout modal.
/// Returns true once the course lands in My Learning.
Future<bool> showCourseCheckoutDialog(
  BuildContext context, {
  required Course course,
}) async {
  final enrolled = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black54,
    builder: (_) => CourseCheckoutDialog(course: course),
  );

  return enrolled ?? false;
}

class CourseCheckoutDialog extends StatefulWidget {
  const CourseCheckoutDialog({required this.course});

  final Course course;

  @override
  State<CourseCheckoutDialog> createState() => _CourseCheckoutDialogState();
}

class _CourseCheckoutDialogState extends State<CourseCheckoutDialog> {
  bool isConfirmed = false;
  bool isSaving = false;
  String? errorMessage;

  /// Confirming the order only opens the payment step. The enrollment is
  /// saved once the payment itself comes back.
  Future<void> confirmPurchase() async {
    setState(() {
      errorMessage = null;
      isSaving = true;
    });

    final payment = await showPaymentMethodSheet(
      context,
      amount: widget.course.price,
      itemName: widget.course.title,
    );

    if (!mounted) return;

    if (payment == null) {
      setState(() => isSaving = false);
      return;
    }

    final enrolled = context.read<EnrollmentProvider>().enroll(widget.course);

    setState(() {
      isSaving = false;
      isConfirmed = enrolled;
      errorMessage = enrolled ? null : 'You already own this course.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 22),
        child: isConfirmed ? buildSuccessStep() : buildCheckoutStep(),
      ),
    );
  }

  Widget buildCheckoutStep() {
    final course = widget.course;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Confirm your purchase',
                style: TextStyle(
                  color: Color(0xFF101828),
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Close checkout',
              onPressed: () => Navigator.pop(context, false),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 34, height: 34),
              icon: const Icon(
                LucideIcons.x,
                color: Color(0xFF667085),
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                course.imagePath,
                width: 84,
                height: 58,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF101828),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    course.instructorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF667085),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Divider(height: 1, color: Color(0xFFEAECF0)),
        const SizedBox(height: 16),
        _CheckoutRow(label: 'Price', value: course.price),
        if (course.discountLabel != null) ...[
          const SizedBox(height: 10),
          _CheckoutRow(
            label: 'Discount',
            value: course.discountLabel!,
            valueColor: const Color(0xFF16A34A),
          ),
        ],
        const SizedBox(height: 14),
        const Divider(height: 1, color: Color(0xFFEAECF0)),
        const SizedBox(height: 14),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Total',
                style: TextStyle(
                  color: Color(0xFF101828),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              course.price,
              style: const TextStyle(
                color: _blue,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: 12),
          Text(
            errorMessage!,
            style: const TextStyle(
              color: Color(0xFFD92D20),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 20),
        _DialogActions(
          cancelLabel: 'Cancel',
          confirmLabel: isSaving ? 'Processing…' : 'Continue to payment',
          onCancel: isSaving ? null : () => Navigator.pop(context, false),
          onConfirm: isSaving ? null : confirmPurchase,
        ),
      ],
    );
  }

  Widget buildSuccessStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        const CircleAvatar(
          radius: 28,
          backgroundColor: Color(0xFFDCFCE7),
          child: Icon(LucideIcons.check, size: 28, color: Color(0xFF16A34A)),
        ),
        const SizedBox(height: 16),
        const Text(
          "You're enrolled!",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF101828),
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: widget.course.title,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const TextSpan(text: ' has been added to My Learning.'),
            ],
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF475467),
            fontSize: 14,
            height: 1.6,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 20),
        _DialogActions(
          cancelLabel: 'Keep browsing',
          confirmLabel: 'Go to My Learning',
          onCancel: () => Navigator.pop(context, false),
          onConfirm: () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}

class _CheckoutRow extends StatelessWidget {
  const _CheckoutRow({
    required this.label,
    required this.value,
    this.valueColor = const Color(0xFF475467),
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF475467),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _DialogActions extends StatelessWidget {
  const _DialogActions({
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
  });

  final String cancelLabel;
  final String confirmLabel;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: onCancel,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF344054),
                side: const BorderSide(color: _borderColor),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Text(cancelLabel, textAlign: TextAlign.center),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: onConfirm,
              style: FilledButton.styleFrom(
                backgroundColor: _blue,
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF9EC4FA),
                disabledForegroundColor: Colors.white,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              child: Text(confirmLabel, textAlign: TextAlign.center),
            ),
          ),
        ),
      ],
    );
  }
}
