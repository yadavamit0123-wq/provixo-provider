import 'package:edemand_partner/data/model/providerGstModel.dart';

class ProviderGstHelper {
  static bool isPositive(String? value) {
    if (value == null || value.trim().isEmpty) return false;
    return (double.tryParse(value.replaceAll(',', '')) ?? 0) > 0;
  }

  /// GST deduction UI is shown only when the order snapshot says GST was applied.
  static bool isApplied(ProviderGstSnapshot? snapshot) =>
      snapshot?.isApplied == true;

  /// Provider earnings for GST orders come from stored gst_provider_payout.
  static String earningsAmount({
    required ProviderGstSnapshot? snapshot,
    required String? fallback,
  }) {
    if (isApplied(snapshot) && snapshot!.hasPayout) {
      return snapshot.gstProviderPayout!;
    }
    return fallback ?? '0';
  }
}
