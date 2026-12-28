import '../../app/generalImports.dart';

class GstRepository {
  Future<GstProfile> getGstProfile() async {
    try {
      final Map<String, dynamic> response = await ApiClient.post(
        url: ApiUrl.getGstProfile,
        parameter: {},
        useAuthToken: true,
      );
      if (response['error'] == true) {
        throw ApiException(
          response['message']?.toString() ?? 'somethingWentWrong',
        );
      }
      final data = response['data'];
      if (data is! Map) {
        throw ApiException(
          response['message']?.toString() ?? 'somethingWentWrong',
        );
      }
      return GstProfile.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  Future<Map<String, dynamic>> saveGstProfile({
    required Map<String, dynamic> parameters,
  }) async {
    try {
      final Map<String, dynamic> response = await ApiClient.post(
        url: ApiUrl.saveGstProfile,
        parameter: parameters,
        useAuthToken: true,
      );
      if (response['error'] == true) {
        throw ApiException(
          response['message']?.toString() ?? 'somethingWentWrong',
        );
      }
      final data = response['data'];
      return {
        'message': response['message']?.toString() ?? '',
        'bank_verified': data is Map
            ? data['bank_verified']?.toString() ?? ''
            : '',
        'tcs_eligible': data is Map
            ? data['tcs_eligible']?.toString() ?? ''
            : '',
        'gst_enabled': data is Map ? data['gst_enabled']?.toString() ?? '' : '',
      };
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  Future<DataOutput<GstCommissionInvoice>> getGstInvoices({
    required int offset,
    required int limit,
  }) async {
    try {
      final Map<String, dynamic> response = await ApiClient.post(
        url: ApiUrl.getGstInvoices,
        parameter: {
          ApiParam.limit: limit,
          ApiParam.offset: offset,
        },
        useAuthToken: true,
      );
      if (response['error'] == true) {
        throw ApiException(
          response['message']?.toString() ?? 'somethingWentWrong',
        );
      }
      final raw = response['data'];
      final List list = raw is List ? raw : [];
      final invoices = list
          .whereType<Map>()
          .map(
            (e) => GstCommissionInvoice.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
      return DataOutput(
        total: int.tryParse(response['total']?.toString() ?? '0') ?? 0,
        modelList: invoices,
      );
    } catch (e) {
      throw ApiException(e.toString());
    }
  }
}
