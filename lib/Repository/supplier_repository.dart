import '../Data/Network/api_client.dart';
import '../Data/Appurl/app_url.dart';

class SupplierRepository {
  static Future<Map<String, dynamic>> getSuppliers() async {
    return await ApiClient.get(AppUrl.suppliers);
  }

  static Future<Map<String, dynamic>> addSupplier(
    Map<String, dynamic> body,
  ) async {
    return await ApiClient.post(AppUrl.suppliers, body: body);
  }

  static Future<Map<String, dynamic>> updateSupplier(
    int id,
    Map<String, dynamic> body,
  ) async {
    return await ApiClient.put("${AppUrl.suppliers}/$id", body: body);
  }

  static Future<Map<String, dynamic>> deleteSupplier(int id) async {
    return await ApiClient.delete("${AppUrl.suppliers}/$id");
  }
}
