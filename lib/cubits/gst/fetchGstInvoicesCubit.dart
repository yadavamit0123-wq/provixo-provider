import '../../app/generalImports.dart';

abstract class FetchGstInvoicesState {}

class FetchGstInvoicesInitial extends FetchGstInvoicesState {}

class FetchGstInvoicesInProgress extends FetchGstInvoicesState {}

class FetchGstInvoicesSuccess extends FetchGstInvoicesState {
  FetchGstInvoicesSuccess({
    required this.invoices,
    required this.offset,
    required this.total,
    required this.isLoadingMore,
    required this.hasError,
  });

  final List<GstCommissionInvoice> invoices;
  final int offset;
  final int total;
  final bool isLoadingMore;
  final bool hasError;

  FetchGstInvoicesSuccess copyWith({
    List<GstCommissionInvoice>? invoices,
    int? offset,
    int? total,
    bool? isLoadingMore,
    bool? hasError,
  }) {
    return FetchGstInvoicesSuccess(
      invoices: invoices ?? this.invoices,
      offset: offset ?? this.offset,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasError: hasError ?? this.hasError,
    );
  }
}

class FetchGstInvoicesFailure extends FetchGstInvoicesState {
  FetchGstInvoicesFailure(this.errorMessage);
  final String errorMessage;
}

class FetchGstInvoicesCubit extends Cubit<FetchGstInvoicesState> {
  FetchGstInvoicesCubit() : super(FetchGstInvoicesInitial());

  final GstRepository _repository = GstRepository();

  Future<void> fetchGstInvoices() async {
    try {
      emit(FetchGstInvoicesInProgress());
      final result = await _repository.getGstInvoices(
        offset: 0,
        limit: UiUtils.limit,
      );
      emit(
        FetchGstInvoicesSuccess(
          invoices: result.modelList,
          offset: result.modelList.length,
          total: result.total,
          isLoadingMore: false,
          hasError: false,
        ),
      );
    } catch (e) {
      emit(FetchGstInvoicesFailure(e.toString()));
    }
  }

  Future<void> fetchMoreGstInvoices() async {
    if (state is! FetchGstInvoicesSuccess) return;
    final current = state as FetchGstInvoicesSuccess;
    if (current.isLoadingMore) return;
    try {
      emit(current.copyWith(isLoadingMore: true));
      final result = await _repository.getGstInvoices(
        offset: current.offset,
        limit: UiUtils.limit,
      );
      final invoices = [...current.invoices, ...result.modelList];
      emit(
        FetchGstInvoicesSuccess(
          invoices: invoices,
          offset: invoices.length,
          total: result.total,
          isLoadingMore: false,
          hasError: false,
        ),
      );
    } catch (e) {
      emit(current.copyWith(isLoadingMore: false, hasError: true));
    }
  }

  bool hasMoreData() {
    if (state is FetchGstInvoicesSuccess) {
      final current = state as FetchGstInvoicesSuccess;
      return current.offset < current.total;
    }
    return false;
  }
}
