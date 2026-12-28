import '../../app/generalImports.dart';

abstract class FetchGstProfileState {}

class FetchGstProfileInitial extends FetchGstProfileState {}

class FetchGstProfileInProgress extends FetchGstProfileState {}

class FetchGstProfileSuccess extends FetchGstProfileState {
  FetchGstProfileSuccess(this.profile);
  final GstProfile profile;
}

class FetchGstProfileFailure extends FetchGstProfileState {
  FetchGstProfileFailure(this.errorMessage);
  final String errorMessage;
}

class FetchGstProfileCubit extends Cubit<FetchGstProfileState> {
  FetchGstProfileCubit() : super(FetchGstProfileInitial());

  final GstRepository _repository = GstRepository();

  Future<void> fetchGstProfile() async {
    try {
      emit(FetchGstProfileInProgress());
      final profile = await _repository.getGstProfile();
      emit(FetchGstProfileSuccess(profile));
    } catch (e) {
      emit(FetchGstProfileFailure(e.toString()));
    }
  }
}
