import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../Repository/product_repository.dart';

class ProductState {
  final List<Map<String, dynamic>> products;
  final bool isLoading;
  final String? errorMessage;

  ProductState({
    this.products = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  ProductState copyWith({
    List<Map<String, dynamic>>? products,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ProductState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class ProductNotifier extends StateNotifier<ProductState> {
  ProductNotifier() : super(ProductState());

  Future<void> fetchProducts({bool showLoader = false}) async {
    if (showLoader) {
      state = state.copyWith(
        isLoading: true,
        errorMessage: null,
      );
    }

    final res = await ProductRepository.getProducts();
    print("GET PRODUCTS RESPONSE: $res");

    final data = res['data'];

    if (data is List) {
      state = state.copyWith(
        products: List<Map<String, dynamic>>.from(data),
        isLoading: false,
        errorMessage: null,
      );
    } else if (res is List) {
      state = state.copyWith(
        products: List<Map<String, dynamic>>.from(res as Iterable<dynamic>),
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

  Future<Map<String, dynamic>> addProduct(Map<String, dynamic> body) async {
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
    );

    final res = await ProductRepository.addProduct(body);
    print("ADD PRODUCT RESPONSE: $res");

    if (res["success"] == false) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: res["message"]?.toString(),
      );

      return {
        "success": false,
        "message": res["message"] ?? "Failed to add product",
      };
    }

    await fetchProducts();

    return {
      "success": true,
      "message": res["message"] ?? "Product created",
    };
  }

  Future<Map<String, dynamic>> deleteProduct(int id) async {
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
    );

    final res = await ProductRepository.deleteProduct(id);
    print("DELETE PRODUCT RESPONSE: $res");

    if (res["success"] == false) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: res["message"]?.toString(),
      );

      return {
        "success": false,
        "message": res["message"] ?? "Failed to delete product",
      };
    }

    await fetchProducts();

    return {
      "success": true,
      "message": res["message"] ?? "Product deleted",
    };
  }
}

final productProvider = StateNotifierProvider<ProductNotifier, ProductState>(
      (ref) => ProductNotifier(),
);