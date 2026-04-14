import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../Repository/sales_repository.dart';

final salesProvider =
StateNotifierProvider<SalesNotifier, SalesState>((ref) {
  return SalesNotifier();
});

class SalesState {
  final bool isLoading;
  final List<Map<String, dynamic>> sales;

  const SalesState({
    this.isLoading = false,
    this.sales = const [],
  });

  SalesState copyWith({
    bool? isLoading,
    List<Map<String, dynamic>>? sales,
  }) {
    return SalesState(
      isLoading: isLoading ?? this.isLoading,
      sales: sales ?? this.sales,
    );
  }
}

class SalesNotifier extends StateNotifier<SalesState> {
  SalesNotifier() : super(const SalesState());

  Future<void> fetchSales({bool showLoader = true}) async {
    if (showLoader) {
      state = state.copyWith(isLoading: true);
    }

    final res = await SalesRepository.getSales();

    if (res['data'] is List) {
      state = state.copyWith(
        isLoading: false,
        sales: List<Map<String, dynamic>>.from(res['data']),
      );
    } else {
      state = state.copyWith(
        isLoading: false,
        sales: [],
      );
    }
  }

  Future<Map<String, dynamic>> addSale(Map<String, dynamic> body) async {
    final res = await SalesRepository.addSale(body);

    if (res['message'] == 'Sale saved successfully') {
      await fetchSales(showLoader: false);
      return {
        "success": true,
        "data": res,
      };
    }

    return {
      "success": false,
      "message": res['message'] ?? 'Failed to add sale',
    };
  }
}