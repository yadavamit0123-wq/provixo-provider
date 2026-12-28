import 'package:edemand_partner/app/generalImports.dart';
import 'package:flutter/material.dart';

/// GST commission deduction rows. Renders nothing unless GST was applied.
class GstDeductionRows extends StatelessWidget {
  const GstDeductionRows({
    super.key,
    required this.snapshot,
    this.showPayout = true,
  });

  final ProviderGstSnapshot? snapshot;
  final bool showPayout;

  @override
  Widget build(BuildContext context) {
    if (!ProviderGstHelper.isApplied(snapshot)) {
      return const SizedBox.shrink();
    }
    final gst = snapshot!;
    final rows = <Widget>[];

    void addAmountRow(String titleKey, String? amount, {String prefix = '-'}) {
      if (!ProviderGstHelper.isPositive(amount) && titleKey != 'commission') {
        return;
      }
      if ((amount ?? '').trim().isEmpty) return;
      rows.add(const SizedBox(height: 5));
      rows.add(
        _row(
          context,
          title: titleKey.translate(context: context),
          value: prefix.isEmpty
              ? amount!.replaceAll(',', '').priceFormat(context)
              : '$prefix ${amount!.replaceAll(',', '').priceFormat(context)}',
        ),
      );
    }

    if ((gst.gstCommissionAmount ?? '').trim().isNotEmpty) {
      addAmountRow('commission', gst.gstCommissionAmount);
    }
    addAmountRow('commissionCgst', gst.gstCommissionCgst);
    addAmountRow('commissionSgst', gst.gstCommissionSgst);
    addAmountRow('commissionIgst', gst.gstCommissionIgst);
    addAmountRow('tcs', gst.tcsAmount);
    if (showPayout && gst.hasPayout) {
      rows.add(const SizedBox(height: 5));
      rows.add(
        _row(
          context,
          title: 'providerPayout'.translate(context: context),
          value: gst.gstProviderPayout!.replaceAll(',', '').priceFormat(context),
          emphasize: true,
        ),
      );
    }
    if ((gst.providerInvoiceNo ?? '').trim().isNotEmpty) {
      rows.add(const SizedBox(height: 5));
      rows.add(
        _row(
          context,
          title: 'commissionInvoice'.translate(context: context),
          value: gst.providerInvoiceNo!,
        ),
      );
    }

    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  Widget _row(
    BuildContext context, {
    required String title,
    required String value,
    bool emphasize = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: CustomText(
            title,
            fontSize: 14,
            fontWeight: emphasize ? FontWeight.w700 : FontWeight.w400,
            color: Theme.of(context).colorScheme.blackColor,
            maxLines: 2,
          ),
        ),
        CustomText(
          value,
          fontSize: 14,
          fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
          color: emphasize
              ? Theme.of(context).colorScheme.accentColor
              : Theme.of(context).colorScheme.blackColor,
        ),
      ],
    );
  }
}
