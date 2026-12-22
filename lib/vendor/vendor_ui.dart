import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_colors.dart';

const Color kVendorAmber = Color(0xFFF7B500);

PreferredSizeWidget vendorSetupAppBar(
  BuildContext context,
  String title, {
  VoidCallback? onRootBack,
}) {
  return AppBar(
    backgroundColor: AppColors.background,
    surfaceTintColor: AppColors.background,
    elevation: 0,
    scrolledUnderElevation: 0,
    titleSpacing: 0,
    automaticallyImplyLeading: false,
    shape: const Border(
      bottom: BorderSide(color: AppColors.divider, width: 1),
    ),
    leading: IconButton(
      onPressed: () {
        final nav = Navigator.of(context);
        if (nav.canPop()) {
          nav.pop();
        } else {
          onRootBack?.call();
        }
      },
      icon: Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          color: AppColors.cardBackground,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.arrow_back_ios_new,
          color: AppColors.textPrimary,
          size: 10,
        ),
      ),
    ),
    title: Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class VendorSetupHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const VendorSetupHeading({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class VendorLabeledField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final TextCapitalization textCapitalization;

  const VendorLabeledField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          cursorColor: AppColors.primary,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: vendorInputDecoration(hint),
          validator: validator ??
              (v) => (v == null || v.trim().isEmpty)
                  ? 'This field is required'
                  : null,
        ),
      ],
    );
  }
}

InputDecoration vendorInputDecoration(String hint) {
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c, width: w),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
    filled: true,
    fillColor: AppColors.inputBackground,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    border: border(AppColors.divider),
    enabledBorder: border(AppColors.divider),
    focusedBorder: border(AppColors.primary, 1.5),
    errorBorder: border(AppColors.error),
    focusedErrorBorder: border(AppColors.error, 1.5),
    errorStyle: const TextStyle(color: AppColors.error, fontSize: 12),
  );
}

class VendorPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final Color color;
  final Color textColor;

  const VendorPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.color = AppColors.primary,
    this.textColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          disabledBackgroundColor: color.withAlpha(153),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
        ),
        child: loading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: textColor,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
      ),
    );
  }
}

void showVendorSnack(BuildContext context, String message,
    {bool success = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: success ? AppColors.success : AppColors.error,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

const List<String> kPakistanBanks = [
  'Allied Bank',
  'Askari Bank',
  'Bank Alfalah',
  'Bank Al Habib',
  'BankIslami',
  'Faysal Bank',
  'Habib Bank Limited (HBL)',
  'Habib Metropolitan Bank',
  'JS Bank',
  'MCB Bank',
  'Meezan Bank',
  'National Bank of Pakistan',
  'Soneri Bank',
  'Standard Chartered',
  'United Bank Limited (UBL)',
];

final List<TextInputFormatter> vendorNtnFormatters = [
  FilteringTextInputFormatter.allow(RegExp(r'[0-9-]')),
  LengthLimitingTextInputFormatter(15),
];

String? vendorNtnValidator(String? v) {
  final t = (v ?? '').trim();
  if (t.isEmpty) return 'This field is required';
  final ntn = RegExp(r'^[0-9]{7}-?[0-9]$');
  final cnicNtn = RegExp(r'^[0-9]{5}-?[0-9]{7}-?[0-9]$');
  if (!ntn.hasMatch(t) && !cnicNtn.hasMatch(t)) {
    return 'Enter a valid NTN, e.g. 1234567-8 or 42101-1234567-1';
  }
  return null;
}

Future<String?> showBankSheet(BuildContext context, String? selected) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF1A1A1A),
    barrierColor: Colors.black.withAlpha(170),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: const Color(0xFF555555), borderRadius: BorderRadius.circular(2)),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Select Bank',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: 12),
                itemCount: kPakistanBanks.length,
                itemBuilder: (_, i) {
                  final bank = kPakistanBanks[i];
                  final on = bank == selected;
                  return ListTile(
                    onTap: () => Navigator.pop(ctx, bank),
                    leading: const Icon(Icons.account_balance_outlined, color: AppColors.primary, size: 20),
                    title: Text(
                      bank,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: on ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    trailing: on ? const Icon(Icons.check_circle, color: AppColors.primary, size: 20) : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class VendorBankField extends FormField<String> {
  VendorBankField({
    super.key,
    super.initialValue,
    required ValueChanged<String> onChanged,
    String hint = 'Select your bank',
  }) : super(
          validator: (v) => v == null || v.isEmpty ? 'Please select your bank' : null,
          builder: (state) {
            final value = state.value;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                final picked = await showBankSheet(state.context, value);
                if (picked == null) return;
                state.didChange(picked);
                onChanged(picked);
              },
              child: InputDecorator(
                isEmpty: value == null || value.isEmpty,
                decoration: vendorInputDecoration(hint).copyWith(
                  errorText: state.errorText,
                  suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
                ),
                child: Text(value ?? '', style: const TextStyle(color: AppColors.textPrimary, fontSize: 14)),
              ),
            );
          },
        );
}
