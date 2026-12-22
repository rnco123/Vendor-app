import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_colors.dart';
import '../email_signin_screen.dart';
import '../shared/app_log.dart';
import '../shared/network_check.dart';
import 'vendor_documents_screen.dart';
import 'vendor_profile_submitted_sheet.dart';
import 'vendor_ui.dart';

class _PayOption {
  final String key;
  final String title;
  final String subtitle;
  final String? asset;
  final IconData icon;

  const _PayOption(this.key, this.title, this.subtitle, this.icon, [this.asset]);
}

const _options = [
  _PayOption('jazzcash', 'JazzCash', 'Mobile wallet · Instant transfer',
      Icons.account_balance_wallet_outlined, 'assets/images/jazzcash.png'),
  _PayOption('easypaisa', 'Easypaisa', 'Mobile wallet · Fast & secure',
      Icons.account_balance_wallet_outlined, 'assets/images/easypaisa.png'),
  _PayOption('bank_transfer', 'Bank Transfer', 'IBFT · Direct to account',
      Icons.account_balance_outlined),
];

class VendorPaymentOptionScreen extends StatefulWidget {
  const VendorPaymentOptionScreen({super.key});

  @override
  State<VendorPaymentOptionScreen> createState() =>
      _VendorPaymentOptionScreenState();
}

class _VendorPaymentOptionScreenState extends State<VendorPaymentOptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _walletTitle = TextEditingController();
  final _walletNumber = TextEditingController();
  final _bankTitle = TextEditingController();
  final _bankName = TextEditingController();
  final _bankNumber = TextEditingController();
  final _bankIban = TextEditingController();
  Map<String, dynamic> _saved = {};
  String? _selected;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  @override
  void dispose() {
    _walletTitle.dispose();
    _walletNumber.dispose();
    _bankTitle.dispose();
    _bankName.dispose();
    _bankNumber.dispose();
    _bankIban.dispose();
    super.dispose();
  }

  Future<void> _prefill() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final doc =
          await FirebaseFirestore.instance.collection('vendors').doc(uid).get();
      final methods = doc.data()?['payment_methods'];
      if (methods is! Map || !mounted) return;
      _saved = Map<String, dynamic>.from(methods);
      final active = _saved['active'];
      if (active is String && _options.any((o) => o.key == active)) {
        _select(active);
      }
    } catch (e, st) {
      AppLog.caught('lib/vendor/vendor_payment_option_screen.dart:prefill', e, st);
    }
  }

  String _savedText(String method, String field) {
    final m = _saved[method];
    if (m is! Map) return '';
    final v = m[field];
    return v is String ? v : '';
  }

  void _select(String key) {
    setState(() {
      _selected = key;
      if (key == 'bank_transfer') {
        _bankTitle.text = _savedText(key, 'account_title');
        _bankName.text = _savedText(key, 'bank_name');
        _bankNumber.text = _savedText(key, 'account_number');
        _bankIban.text = _savedText(key, 'iban');
      } else {
        _walletTitle.text = _savedText(key, 'account_title');
        _walletNumber.text = _savedText(key, 'account_number');
      }
    });
  }

  Map<String, String> _details() {
    if (_selected == 'bank_transfer') {
      return {
        'account_title': _bankTitle.text.trim(),
        'bank_name': _bankName.text.trim(),
        'account_number': _bankNumber.text.trim(),
        'iban': _bankIban.text.trim().toUpperCase(),
      };
    }
    return {
      'account_title': _walletTitle.text.trim(),
      'account_number': _walletNumber.text.trim(),
    };
  }

  Future<void> _complete() async {
    if (_selected == null) {
      showVendorSnack(context, 'Please choose a payment option.');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    if (!await hasInternet()) {
      if (mounted) showVendorSnack(context, offlineMessage);
      return;
    }
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance.collection('vendors').doc(uid).set({
        'payment_methods': {'active': _selected, _selected!: _details()},
        'profile_step': 'submitted',
        'approval_status': 'pending',
        'submitted_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (!mounted) return;
      setState(() => _saving = false);
      await showVendorSubmittedSheet(context);
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const EmailLoginScreen()),
        (_) => false,
      );
    } catch (e, st) {
      AppLog.caught('lib/vendor/vendor_payment_option_screen.dart:complete', e, st);
      if (mounted) {
        setState(() => _saving = false);
        showVendorSnack(context, 'Could not submit your profile. Please try again.');
      }
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'This field is required' : null;

  String? _mobile(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'This field is required';
    if (!RegExp(r'^03[0-9]{9}$').hasMatch(t)) {
      return 'Enter a valid mobile number, e.g. 03001234567';
    }
    return null;
  }

  String? _accountNumber(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'This field is required';
    if (!RegExp(r'^[0-9]{6,20}$').hasMatch(t)) {
      return 'Enter a valid account number (digits only)';
    }
    return null;
  }

  String? _iban(String? v) {
    final t = (v ?? '').trim().toUpperCase();
    if (t.isEmpty) return 'This field is required';
    if (!RegExp(r'^PK[0-9]{2}[A-Z]{4}[0-9]{16}$').hasMatch(t)) {
      return 'Enter a valid IBAN, e.g. PK36SCBL0000001123456702';
    }
    return null;
  }

  Widget _fields(String key) {
    if (key == 'bank_transfer') {
      return Column(
        key: const ValueKey('bank_transfer'),
        children: [
          VendorLabeledField(
            label: 'Account Title',
            hint: 'Name on the bank account',
            controller: _bankTitle,
            textCapitalization: TextCapitalization.words,
            validator: _required,
          ),
          const SizedBox(height: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Bank Name',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              VendorBankField(
                initialValue: _bankName.text.isEmpty ? null : _bankName.text,
                onChanged: (v) => _bankName.text = v,
              ),
            ],
          ),
          const SizedBox(height: 14),
          VendorLabeledField(
            label: 'Account Number',
            hint: 'Enter account number',
            controller: _bankNumber,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(20),
            ],
            validator: _accountNumber,
          ),
          const SizedBox(height: 14),
          VendorLabeledField(
            label: 'IBAN',
            hint: 'PK00XXXX0000000000000000',
            controller: _bankIban,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
              LengthLimitingTextInputFormatter(24),
            ],
            validator: _iban,
          ),
        ],
      );
    }
    final name = key == 'jazzcash' ? 'JazzCash' : 'Easypaisa';
    return Column(
      key: ValueKey(key),
      children: [
        VendorLabeledField(
          label: 'Account Title',
          hint: 'Name on the $name account',
          controller: _walletTitle,
          textCapitalization: TextCapitalization.words,
          validator: _required,
        ),
        const SizedBox(height: 14),
        VendorLabeledField(
          label: '$name Mobile Number',
          hint: '03XXXXXXXXX',
          controller: _walletNumber,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(11),
          ],
          validator: _mobile,
        ),
      ],
    );
  }

  Widget _logo(_PayOption o) {
    final fallback = Icon(o.icon, color: AppColors.textPrimary, size: 22);
    return Container(
      width: 44,
      height: 44,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: o.asset == null
          ? fallback
          : Image.asset(
              o.asset!,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }

  Widget _card(_PayOption o) {
    final selected = _selected == o.key;
    return GestureDetector(
      onTap: _saving || _selected == o.key ? null : () => _select(o.key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.selectedPaymentBg : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            _logo(o),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    o.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    o.subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: vendorSetupAppBar(
        context,
        'Profile Setup',
        onRootBack: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const VendorDocumentsScreen()),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                children: [
                  const VendorSetupHeading(
                    title: 'Choose Payment Option',
                    subtitle:
                        'Pick your preferred method to receive payments for your services.',
                  ),
                  const SizedBox(height: 24),
                  for (final o in _options) ...[
                    _card(o),
                    if (_selected == o.key) ...[
                      const SizedBox(height: 14),
                      _fields(o.key),
                      const SizedBox(height: 6),
                    ],
                    const SizedBox(height: 12),
                  ],
                ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: VendorPrimaryButton(
                label: 'Complete Profile',
                loading: _saving,
                onPressed: _complete,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
