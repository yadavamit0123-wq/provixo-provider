/// Provider GST snapshot from get_orders. Amounts are display-only.
class ProviderGstSnapshot {
  ProviderGstSnapshot({
    this.gstBillingApplied,
    this.gstCommissionPercent,
    this.gstCommissionAmount,
    this.gstCommissionGst,
    this.gstCommissionCgst,
    this.gstCommissionSgst,
    this.gstCommissionIgst,
    this.tcsAmount,
    this.gstProviderPayout,
    this.providerInvoiceNo,
    this.commissionGstSupplyType,
    this.providerGstState,
  });

  factory ProviderGstSnapshot.fromJson(Map<String, dynamic> json) {
    return ProviderGstSnapshot(
      gstBillingApplied: json['gst_billing_applied']?.toString(),
      gstCommissionPercent: json['gst_commission_percent']?.toString(),
      gstCommissionAmount: json['gst_commission_amount']?.toString(),
      gstCommissionGst: json['gst_commission_gst']?.toString(),
      gstCommissionCgst: json['gst_commission_cgst']?.toString(),
      gstCommissionSgst: json['gst_commission_sgst']?.toString(),
      gstCommissionIgst: json['gst_commission_igst']?.toString(),
      tcsAmount: json['tcs_amount']?.toString(),
      gstProviderPayout: json['gst_provider_payout']?.toString(),
      providerInvoiceNo: json['provider_invoice_no']?.toString(),
      commissionGstSupplyType: json['commission_gst_supply_type']?.toString(),
      providerGstState: json['provider_gst_state']?.toString(),
    );
  }

  final String? gstBillingApplied;
  final String? gstCommissionPercent;
  final String? gstCommissionAmount;
  final String? gstCommissionGst;
  final String? gstCommissionCgst;
  final String? gstCommissionSgst;
  final String? gstCommissionIgst;
  final String? tcsAmount;
  final String? gstProviderPayout;
  final String? providerInvoiceNo;
  final String? commissionGstSupplyType;
  final String? providerGstState;

  bool get isApplied => gstBillingApplied == '1';

  bool get hasPayout =>
      gstProviderPayout != null && gstProviderPayout!.trim().isNotEmpty;

  Map<String, dynamic> toJson() => {
    'gst_billing_applied': gstBillingApplied,
    'gst_commission_percent': gstCommissionPercent,
    'gst_commission_amount': gstCommissionAmount,
    'gst_commission_gst': gstCommissionGst,
    'gst_commission_cgst': gstCommissionCgst,
    'gst_commission_sgst': gstCommissionSgst,
    'gst_commission_igst': gstCommissionIgst,
    'tcs_amount': tcsAmount,
    'gst_provider_payout': gstProviderPayout,
    'provider_invoice_no': providerInvoiceNo,
    'commission_gst_supply_type': commissionGstSupplyType,
    'provider_gst_state': providerGstState,
  };
}

class GstCategoryOption {
  GstCategoryOption({required this.id, required this.name});

  factory GstCategoryOption.fromJson(Map<String, dynamic> json) {
    return GstCategoryOption(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  final String id;
  final String name;
}

class GstProfile {
  GstProfile({
    this.legalName,
    this.pan,
    this.operatingState,
    this.address,
    this.gstRegistered,
    this.gstin,
    this.previousFyTurnover,
    this.currentFyTurnover,
    this.serviceCategories = const [],
    this.annualTurnoverDeclaration,
    this.bankVerified,
    this.tcsEligible,
    this.gstEnabled,
    this.kycStatus,
    this.states = const [],
    this.categories = const [],
  });

  factory GstProfile.fromJson(Map<String, dynamic> json) {
    final rawCategories = json['service_categories'];
    final List<String> selectedCategories = [];
    if (rawCategories is List) {
      selectedCategories.addAll(
        rawCategories.map((e) => e.toString()).where((e) => e.isNotEmpty),
      );
    } else if (rawCategories != null &&
        rawCategories.toString().trim().isNotEmpty) {
      selectedCategories.addAll(
        rawCategories
            .toString()
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty),
      );
    }

    final states = <String>[];
    if (json['states'] is List) {
      states.addAll(
        (json['states'] as List)
            .map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty),
      );
    }

    final categories = <GstCategoryOption>[];
    if (json['categories'] is List) {
      for (final item in json['categories'] as List) {
        if (item is Map) {
          categories.add(
            GstCategoryOption.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return GstProfile(
      legalName: json['legal_name']?.toString() ?? '',
      pan: json['pan']?.toString() ?? '',
      operatingState: json['operating_state']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      gstRegistered: json['gst_registered']?.toString() ?? '0',
      gstin: json['gstin']?.toString() ?? '',
      previousFyTurnover: json['previous_fy_turnover']?.toString() ?? '',
      currentFyTurnover: json['current_fy_turnover']?.toString() ?? '',
      serviceCategories: selectedCategories,
      annualTurnoverDeclaration:
          json['annual_turnover_declaration']?.toString() ?? '',
      bankVerified: json['bank_verified']?.toString() ?? '0',
      tcsEligible: json['tcs_eligible']?.toString() ?? '0',
      gstEnabled: json['gst_enabled']?.toString() ?? '0',
      kycStatus: json['kyc_status']?.toString() ?? '',
      states: states,
      categories: categories,
    );
  }

  final String? legalName;
  final String? pan;
  final String? operatingState;
  final String? address;
  final String? gstRegistered;
  final String? gstin;
  final String? previousFyTurnover;
  final String? currentFyTurnover;
  final List<String> serviceCategories;
  final String? annualTurnoverDeclaration;
  final String? bankVerified;
  final String? tcsEligible;
  final String? gstEnabled;
  final String? kycStatus;
  final List<String> states;
  final List<GstCategoryOption> categories;

  bool get isGstRegistered => gstRegistered == '1';
  bool get isBankVerified => bankVerified == '1';
  bool get isGstToggleOn => gstEnabled == '1';
  bool get hasOperatingState => (operatingState ?? '').trim().isNotEmpty;
}

class GstCommissionInvoice {
  GstCommissionInvoice({
    this.invoiceNo,
    this.invoiceDate,
    this.orderId,
    this.gstCommissionAmount,
    this.gstCommissionGst,
    this.gstCommissionCgst,
    this.gstCommissionSgst,
    this.gstCommissionIgst,
    this.tcsAmount,
    this.gstProviderPayout,
    this.status,
  });

  factory GstCommissionInvoice.fromJson(Map<String, dynamic> json) {
    return GstCommissionInvoice(
      invoiceNo: json['invoice_no']?.toString() ?? '',
      invoiceDate: json['invoice_date']?.toString() ?? '',
      orderId: json['order_id']?.toString() ?? '',
      gstCommissionAmount: json['gst_commission_amount']?.toString() ?? '',
      gstCommissionGst: json['gst_commission_gst']?.toString() ?? '',
      gstCommissionCgst: json['gst_commission_cgst']?.toString() ?? '',
      gstCommissionSgst: json['gst_commission_sgst']?.toString() ?? '',
      gstCommissionIgst: json['gst_commission_igst']?.toString() ?? '',
      tcsAmount: json['tcs_amount']?.toString() ?? '',
      gstProviderPayout: json['gst_provider_payout']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }

  final String? invoiceNo;
  final String? invoiceDate;
  final String? orderId;
  final String? gstCommissionAmount;
  final String? gstCommissionGst;
  final String? gstCommissionCgst;
  final String? gstCommissionSgst;
  final String? gstCommissionIgst;
  final String? tcsAmount;
  final String? gstProviderPayout;
  final String? status;
}

/// Informational GST settings from get_settings. Not used for payouts.
class ProviderGstBillingSettings {
  ProviderGstBillingSettings({
    this.enabled,
    this.companyGstState,
    this.commissionPercent,
    this.commissionGstPercent,
    this.tcsEnabled,
    this.tcsPercent,
  });

  factory ProviderGstBillingSettings.fromJson(Map<String, dynamic> json) {
    return ProviderGstBillingSettings(
      enabled: json['enabled']?.toString(),
      companyGstState: json['company_gst_state']?.toString(),
      commissionPercent: json['commission_percent']?.toString(),
      commissionGstPercent: json['commission_gst_percent']?.toString(),
      tcsEnabled: json['tcs_enabled']?.toString(),
      tcsPercent: json['tcs_percent']?.toString(),
    );
  }

  final String? enabled;
  final String? companyGstState;
  final String? commissionPercent;
  final String? commissionGstPercent;
  final String? tcsEnabled;
  final String? tcsPercent;
}
