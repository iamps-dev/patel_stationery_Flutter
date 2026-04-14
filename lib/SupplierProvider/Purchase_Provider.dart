import 'package:flutter_riverpod/legacy.dart';
import '../Repository/purchases_repository.dart';

class PurchaseState {
  final List<Map<String, dynamic>> purchases;
  final bool isLoading;
  final String? errorMessage;

  PurchaseState({
    this.purchases = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  PurchaseState copyWith({
    List<Map<String, dynamic>>? purchases,
    bool? isLoading,
    String? errorMessage,
  }) {
    return PurchaseState(
      purchases: purchases ?? this.purchases,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class PurchaseNotifier extends StateNotifier<PurchaseState> {
  PurchaseNotifier() : super(PurchaseState());

  Future<void> fetchPurchases({bool showLoader = false}) async {
    if (showLoader) {
      state = state.copyWith(isLoading: true, errorMessage: null);
    }

    final res = await PurchaseRepository.getPurchases();
    print("GET PURCHASES RESPONSE: $res");

    final data = res['data'];

    if (data is List) {
      state = state.copyWith(
        purchases: List<Map<String, dynamic>>.from(data),
        isLoading: false,
        errorMessage: null,
      );
    } else {
      state = state.copyWith(
        isLoading: false,
        errorMessage: res['message']?.toString(),
      );
    }
  }

  Future<Map<String, dynamic>> addPurchase(Map<String, dynamic> body) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final res = await PurchaseRepository.addPurchase(body);
    print("ADD PURCHASE RESPONSE: $res");

    if (res["success"] == false) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: res["message"]?.toString(),
      );

      return {
        "success": false,
        "message": res["message"] ?? "Failed to add purchase",
      };
    }

    await fetchPurchases();

    return {
      "success": true,
      "message": res["message"] ?? "Purchase added successfully",
    };
  }
}

final purchaseProvider = StateNotifierProvider<PurchaseNotifier, PurchaseState>(
  (ref) => PurchaseNotifier(),
);
