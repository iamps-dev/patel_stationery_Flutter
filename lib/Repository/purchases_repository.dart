import '../Data/Network/api_client.dart';
import '../Data/Appurl/app_url.dart';

class PurchaseRepository {
  static Future<Map<String, dynamic>> getPurchases() async {
    return await ApiClient.get(AppUrl.purchases);
  }

  static Future<Map<String, dynamic>> addPurchase(
    Map<String, dynamic> body,
  ) async {
    return await ApiClient.post(AppUrl.purchases, body: body);
  }
}
