import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// What the reader paid with, handed back when the payment goes through.
class PaymentResult {
  const PaymentResult({required this.method, required this.amount});

  final String method;
  final String amount;
}

/// "Choose payment method": the mobile version of the web payment modal.
/// Returns a [PaymentResult] once the payment is confirmed, null on cancel.
Future<PaymentResult?> showPaymentMethodSheet(
  BuildContext context, {
  required String amount,
  required String itemName,
}) {
  return showModalBottomSheet<PaymentResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (_) => PaymentMethodSheet(amount: amount, itemName: itemName),
  );
}

class _PaymentMethod {
  const _PaymentMethod({
    required this.id,
    required this.label,
    required this.hint,
    this.imagePath,
  });

  final String id;
  final String label;
  final String hint;
  final String? imagePath;
}

const _paymentMethods = [
  _PaymentMethod(id: 'visa', label: 'Visa', hint: 'Credit or debit card'),
  _PaymentMethod(
    id: 'mastercard',
    label: 'Mastercard',
    hint: 'Credit or debit card',
    imagePath: 'assets/images/payment/mastercard.png',
  ),
  _PaymentMethod(
    id: 'khqr',
    label: 'KHQR',
    hint: 'Scan with any Cambodian bank app',
    imagePath: 'assets/images/payment/khqr.png',
  ),
];

const _blue = Color(0xFF1682F8);
const _borderColor = Color(0xFFD0D5DD);

class PaymentMethodSheet extends StatefulWidget {
  const PaymentMethodSheet({required this.amount, required this.itemName});

  final String amount;
  final String itemName;

  @override
  State<PaymentMethodSheet> createState() => _PaymentMethodSheetState();
}

class _PaymentMethodSheetState extends State<PaymentMethodSheet> {
  final cardNumberController = TextEditingController();
  final cardNameController = TextEditingController();
  final expiryController = TextEditingController();
  final cvcController = TextEditingController();

  String selectedMethod = 'visa';
  bool isProcessing = false;

  bool get isCardMethod => selectedMethod != 'khqr';

  /// Card payments need every field before the button unlocks. KHQR is
  /// scanned on the phone instead, so there is nothing to fill in here.
  bool get canPay {
    if (!isCardMethod) return true;

    final digits = cardNumberController.text.replaceAll(' ', '');
    final expiry = expiryController.text;

    return digits.length >= 15 &&
        cardNameController.text.trim().isNotEmpty &&
        RegExp(r'^\d{2}/\d{2}$').hasMatch(expiry) &&
        cvcController.text.length >= 3;
  }

  @override
  void dispose() {
    cardNumberController.dispose();
    cardNameController.dispose();
    expiryController.dispose();
    cvcController.dispose();
    super.dispose();
  }

  void selectMethod(String methodId) {
    setState(() {
      selectedMethod = methodId;
    });
  }

  void submitPayment() {
    if (!canPay || isProcessing) return;

    setState(() => isProcessing = true);

    Navigator.pop(
      context,
      PaymentResult(method: selectedMethod, amount: widget.amount),
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: FractionallySizedBox(
        alignment: Alignment.bottomCenter,
        heightFactor: 0.92,
        child: Material(
          color: Colors.white,
          surfaceTintColor: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                buildHeader(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    children: [
                      buildAmountBox(),
                      const SizedBox(height: 18),
                      for (final method in _paymentMethods) ...[
                        buildMethodOption(method),
                        const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 8),
                      if (isCardMethod) buildCardForm() else buildKhqrPanel(),
                    ],
                  ),
                ),
                buildActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Choose payment method',
                  style: TextStyle(
                    color: Color(0xFF101828),
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (widget.itemName.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    widget.itemName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF667085),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: 'Close payment',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(LucideIcons.x, color: Color(0xFF667085), size: 22),
          ),
        ],
      ),
    );
  }

  Widget buildAmountBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Total to pay',
              style: TextStyle(
                color: Color(0xFF475467),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            widget.amount,
            style: const TextStyle(
              color: _blue,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMethodOption(_PaymentMethod method) {
    final isSelected = selectedMethod == method.id;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => selectMethod(method.id),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? _blue : const Color(0xFFE4E7EC),
              width: isSelected ? 1.8 : 1.2,
            ),
          ),
          child: Row(
            children: [
              _MethodLogo(method: method),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.label,
                      style: const TextStyle(
                        color: Color(0xFF101828),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      method.hint,
                      style: const TextStyle(
                        color: Color(0xFF667085),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _MethodRadio(isSelected: isSelected),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCardForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PaymentField(
          label: 'Card number',
          controller: cardNumberController,
          hintText: '1234 5678 9012 3456',
          keyboardType: TextInputType.number,
          inputFormatters: [_CardNumberFormatter()],
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 14),
        _PaymentField(
          label: 'Name on card',
          controller: cardNameController,
          hintText: 'SAMBATH HUY',
          textCapitalization: TextCapitalization.characters,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _PaymentField(
                label: 'Expiry',
                controller: expiryController,
                hintText: 'MM/YY',
                keyboardType: TextInputType.number,
                inputFormatters: [_ExpiryFormatter()],
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _PaymentField(
                label: 'CVC',
                controller: cvcController,
                hintText: '123',
                obscureText: true,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // The image already carries the KHQR header and the account name.
  Widget buildKhqrPanel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAECF0)),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/payment/qr_code.png',
              width: 220,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.amount,
            style: const TextStyle(
              color: Color(0xFF101828),
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Open your banking app, scan this code, then enter the amount '
            'above and confirm on your phone.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF475467),
              fontSize: 14,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildActions() {
    final payLabel = isCardMethod
        ? 'Pay ${widget.amount}'
        : 'I have scanned it';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton(
                    onPressed: isProcessing
                        ? null
                        : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF344054),
                      side: const BorderSide(color: _borderColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: FilledButton(
                    onPressed: canPay && !isProcessing ? submitPayment : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: _blue,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFF9EC4FA),
                      disabledForegroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    child: Text(isProcessing ? 'Processing…' : payLabel),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.lock, size: 14, color: Color(0xFF667085)),
              SizedBox(width: 6),
              Text(
                'Payments are encrypted and secure.',
                style: TextStyle(
                  color: Color(0xFF667085),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Visa has no image asset, so it is drawn as a wordmark like the card itself.
class _MethodLogo extends StatelessWidget {
  const _MethodLogo({required this.method});

  final _PaymentMethod method;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE4E7EC)),
      ),
      child: method.imagePath == null
          ? const Text(
              'VISA',
              style: TextStyle(
                color: Color(0xFF1A1F71),
                fontSize: 13,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                letterSpacing: 0.5,
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(4),
              child: Image.asset(method.imagePath!, fit: BoxFit.contain),
            ),
    );
  }
}

class _MethodRadio extends StatelessWidget {
  const _MethodRadio({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? _blue : Colors.white,
        border: Border.all(
          color: isSelected ? _blue : const Color(0xFFD0D5DD),
          width: 1.5,
        ),
      ),
      child: isSelected
          ? const Icon(Icons.check, size: 16, color: Colors.white)
          : null,
    );
  }
}

class _PaymentField extends StatelessWidget {
  const _PaymentField({
    required this.label,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.keyboardType,
    this.inputFormatters,
    this.obscureText = false,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF101828),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          onChanged: onChanged,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          obscureText: obscureText,
          textCapitalization: textCapitalization,
          style: const TextStyle(
            color: Color(0xFF101828),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(
              color: Color(0xFF98A2B3),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _blue, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

/// Shows the number the way it reads on the card itself: groups of four.
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final capped = digits.substring(0, digits.length.clamp(0, 16));

    final buffer = StringBuffer();
    for (var index = 0; index < capped.length; index++) {
      if (index > 0 && index % 4 == 0) buffer.write(' ');
      buffer.write(capped[index]);
    }

    final text = buffer.toString();

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Inserts the slash as soon as the month is typed, so the field reads MM/YY.
class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final capped = digits.substring(0, digits.length.clamp(0, 4));

    final text = capped.length > 2
        ? '${capped.substring(0, 2)}/${capped.substring(2)}'
        : capped;

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
