import '../Data/Network/api_client.dart';
import '../Data/Appurl/app_url.dart';

class SalesRepository {
  static Future<Map<String, dynamic>> getSales() async {
    return await ApiClient.get(AppUrl.sales);
  }

  static Future<Map<String, dynamic>> addSale(
      Map<String, dynamic> body,
      ) async {
    return await ApiClient.post(AppUrl.sales, body: body);
  }
}