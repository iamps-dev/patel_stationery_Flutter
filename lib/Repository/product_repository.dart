import '../Data/Network/api_client.dart';
import '../Data/Appurl/app_url.dart';

class ProductRepository {
  static Future<Map<String, dynamic>> getProducts() async {
    return await ApiClient.get(AppUrl.products);
  }

  static Future<Map<String, dynamic>> addProduct(
      Map<String, dynamic> body,
      ) async {
    return await ApiClient.post(
      AppUrl.products,
      body: body,
    );
  }

  static Future<Map<String, dynamic>> deleteProduct(int id) async {
    return await ApiClient.delete("${AppUrl.products}/$id");
  }
}