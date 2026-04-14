import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../Repository/supplier_repository.dart';

class SupplierState {
  final List<Map<String, dynamic>> suppliers;
  final bool isLoading;
  final String? errorMessage;

  SupplierState({
    this.suppliers = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  SupplierState copyWith({
    List<Map<String, dynamic>>? suppliers,
    bool? isLoading,
    String? errorMessage,
  }) {
    return SupplierState(
      suppliers: suppliers ?? this.suppliers,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class SupplierNotifier extends StateNotifier<SupplierState> {
  SupplierNotifier() : super(SupplierState());

  Future<void> fetchSuppliers({bool showLoader = false}) async {
    if (showLoader) {
      state = state.copyWith(isLoading: true, errorMessage: null);
    }

    final res = await SupplierRepository.getSuppliers();
    print("GET SUPPLIERS RESPONSE: $res");

    final data = res['data'];

    if (data is List) {
      state = state.copyWith(
        suppliers: List<Map<String, dynamic>>.from(data),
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

  Future<Map<String, dynamic>> addSupplier(Map<String, dynamic> body) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final res = await SupplierRepository.addSupplier(body);
    print("ADD SUPPLIER RESPONSE: $res");

    if (res["success"] == false) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: res["message"]?.toString(),
      );

      return {
        "success": false,
        "message": res["message"] ?? "Failed to add supplier",
      };
    }

    await fetchSuppliers();

    return {
      "success": true,
      "message": res["message"] ?? "Supplier added successfully",
    };
  }

  Future<Map<String, dynamic>> updateSupplier(
    int id,
    Map<String, dynamic> body,
  ) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final res = await SupplierRepository.updateSupplier(id, body);
    print("UPDATE SUPPLIER RESPONSE: $res");

    if (res["success"] == false) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: res["message"]?.toString(),
      );

      return {
        "success": false,
        "message": res["message"] ?? "Failed to update supplier",
      };
    }

    await fetchSuppliers();

    return {
      "success": true,
      "message": res["message"] ?? "Supplier updated successfully",
    };
  }

  Future<Map<String, dynamic>> deleteSupplier(int id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final res = await SupplierRepository.deleteSupplier(id);
    print("DELETE SUPPLIER RESPONSE: $res");

    if (res["success"] == false) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: res["message"]?.toString(),
      );

      return {
        "success": false,
        "message": res["message"] ?? "Failed to delete supplier",
      };
    }

    await fetchSuppliers();

    return {"success": true, "message": res["message"] ?? "Supplier deleted"};
  }
}

final supplierProvider = StateNotifierProvider<SupplierNotifier, SupplierState>(
  (ref) => SupplierNotifier(),
);
