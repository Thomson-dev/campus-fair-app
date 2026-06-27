import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/vendor_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';

class PayoutsScreen extends StatelessWidget {
  const PayoutsScreen({super.key});

  String _fmt(int n) => '₦${n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  @override
  Widget build(BuildContext context) {
    final vCtrl = Get.find<VendorDataController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
        title: Text('Earnings', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ),
      body: Obx(() {
        final now       = DateTime.now();
        final delivered = vCtrl.orders.where((o) => o.status == 'Delivered').toList();
        final allTime   = delivered.fold<int>(0, (s, o) => s + o.total);
        final thisMonth = delivered.where((o) => o.createdAt != null && o.createdAt!.year == now.year && o.createdAt!.month == now.month)
            .fold<int>(0, (s, o) => s + o.total);
        final lastMonthDate = DateTime(now.year, now.month - 1);
        final lastMonth = delivered.where((o) => o.createdAt != null && o.createdAt!.year == lastMonthDate.year && o.createdAt!.month == lastMonthDate.month)
            .fold<int>(0, (s, o) => s + o.total);
        const pendingStatuses = {'Pending', 'Confirmed', 'Ready'};
        final pendingTotal = vCtrl.orders.where((o) => pendingStatuses.contains(o.status)).fold<int>(0, (s, o) => s + o.total);
        final recentDelivered = delivered.take(10).toList();

        return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          // ── Earnings summary ────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.orange,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Collected', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white.withValues(alpha: 0.75))),
                const SizedBox(height: 4),
                Text(_fmt(allTime), style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white, height: 1)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _MiniStat('This month', _fmt(thisMonth)),
                    _MiniDivider(),
                    _MiniStat('Last month', _fmt(lastMonth)),
                    _MiniDivider(),
                    _MiniStat('Not yet delivered', _fmt(pendingTotal)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Payment explanation ──────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.teal.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.teal),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'You collect payment directly from the student — cash or transfer — when you hand over the order. Campus Fair doesn\'t process or hold your money; these totals are based on your delivered orders.',
                    style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.teal, height: 1.6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Bank account ────────────────────────────────────────────
          _SLabel('Bank Account'),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text('Share this with students who prefer to pay by transfer instead of cash.',
                style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted, height: 1.4)),
          ),
          Builder(builder: (context) {
            final bName = vCtrl.bankName.value;
            final acct  = vCtrl.accountNumber.value;
            final aName = vCtrl.accountName.value;
            final hasBank = bName.isNotEmpty || acct.isNotEmpty;
            final maskedAcct = acct.length >= 4
                ? '**** ${acct.substring(acct.length - 4)}'
                : acct;
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: AppColors.teal.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.account_balance_rounded, color: AppColors.teal, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasBank ? bName : 'No bank added',
                          style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                        ),
                        if (hasBank) Text(
                          '$maskedAcct${aName.isNotEmpty ? ' · $aName' : ''}',
                          style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => _showEditBankSheet(context, vCtrl),
                    style: TextButton.styleFrom(foregroundColor: AppColors.orange, padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    child: Text('Edit', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.orange)),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 24),

          // ── Recent deliveries ──────────────────────────────────────────
          _SLabel('Recent Deliveries'),
          if (recentDelivered.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
              child: Text('Delivered orders will show up here.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted)),
            )
          else
            ...recentDelivered.map((o) => _DeliveryRow(order: o)),
        ],
      );
      }),
    );
  }

  void _showEditBankSheet(BuildContext context, VendorDataController vCtrl) {
    final bankCtrl = TextEditingController(text: vCtrl.bankName.value);
    final acctCtrl = TextEditingController(text: vCtrl.accountNumber.value);
    final nameCtrl = TextEditingController(text: vCtrl.accountName.value);
    bool saving = false;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Text('Edit Bank Details', style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              const SizedBox(height: 20),
              _BankField(label: 'Bank Name', controller: bankCtrl, hint: 'e.g. Access Bank'),
              const SizedBox(height: 12),
              _BankField(label: 'Account Number', controller: acctCtrl, hint: '10-digit account number', keyboard: TextInputType.number),
              const SizedBox(height: 12),
              _BankField(label: 'Account Name', controller: nameCtrl, hint: 'As it appears on your account'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: saving ? null : () async {
                    setSheetState(() => saving = true);
                    try {
                      await vCtrl.updateBankDetails(
                        bankNameVal:      bankCtrl.text.trim(),
                        accountNumberVal: acctCtrl.text.trim(),
                        accountNameVal:   nameCtrl.text.trim(),
                      );
                      Navigator.pop(ctx);
                      Get.snackbar('', '',
                        titleText: Text('Bank details saved', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        messageText: Text('Your bank details have been updated.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                        icon: const Icon(Icons.check_circle_rounded, color: AppColors.teal, size: 20),
                        backgroundColor: AppColors.surface,
                        snackPosition: SnackPosition.TOP,
                        margin: const EdgeInsets.all(16),
                        borderRadius: 12,
                      );
                    } catch (_) {
                      setSheetState(() => saving = false);
                      Get.snackbar('Error', 'Could not save bank details.',
                        backgroundColor: AppColors.surface, snackPosition: SnackPosition.TOP,
                        margin: const EdgeInsets.all(16), borderRadius: 12, colorText: AppColors.red,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: saving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text('Save Bank Details', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat(this.label, this.value);
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: Colors.white.withValues(alpha: 0.65))),
        const SizedBox(height: 2),
        Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
      ],
    ),
  );
}

class _MiniDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(width: 1, height: 28, color: Colors.white.withValues(alpha: 0.2), margin: const EdgeInsets.symmetric(horizontal: 12));
}

class _DeliveryRow extends StatelessWidget {
  final Order order;
  const _DeliveryRow({required this.order});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
    child: Row(
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: AppColors.teal.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.check_circle_outline_rounded, color: AppColors.teal, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(order.displayId, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
              Text(order.date, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(order.formattedTotal, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppColors.teal.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(4)),
              child: Text('Delivered', style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w600, color: AppColors.teal)),
            ),
          ],
        ),
      ],
    ),
  );
}

class _SLabel extends StatelessWidget {
  final String text;
  const _SLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text.toUpperCase(), style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.8)),
  );
}

class _BankField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboard;
  const _BankField({required this.label, required this.controller, required this.hint, this.keyboard});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
      const SizedBox(height: 6),
      TextField(
        controller: controller,
        keyboardType: keyboard,
        style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted),
          filled: true,
          fillColor: AppColors.surfaceAlt,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    ],
  );
}
