import '../../app/generalImports.dart';

abstract class SaveGstProfileState {}

class SaveGstProfileInitial extends SaveGstProfileState {}

class SaveGstProfileInProgress extends SaveGstProfileState {}

class SaveGstProfileSuccess extends SaveGstProfileState {
  SaveGstProfileSuccess({
    required this.message,
    required this.bankVerified,
    required this.tcsEligible,
    required this.gstEnabled,
  });

  final String message;
  final String bankVerified;
  final String tcsEligible;
  final String gstEnabled;
}

class SaveGstProfileFailure extends SaveGstProfileState {
  SaveGstProfileFailure(this.errorMessage);
  final String errorMessage;
}

class SaveGstProfileCubit extends Cubit<SaveGstProfileState> {
  SaveGstProfileCubit() : super(SaveGstProfileInitial());

  final GstRepository _repository = GstRepository();

  Future<void> saveGstProfile({
    required Map<String, dynamic> parameters,
  }) async {
    try {
      emit(SaveGstProfileInProgress());
      final result = await _repository.saveGstProfile(parameters: parameters);
      emit(
        SaveGstProfileSuccess(
          message: result['message']?.toString() ?? '',
          bankVerified: result['bank_verified']?.toString() ?? '0',
          tcsEligible: result['tcs_eligible']?.toString() ?? '0',
          gstEnabled: result['gst_enabled']?.toString() ?? '0',
        ),
      );
    } catch (e) {
      emit(SaveGstProfileFailure(e.toString()));
    }
  }
}
