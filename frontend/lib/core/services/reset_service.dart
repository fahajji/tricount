import 'package:http/http.dart' as http;
import 'package:prbd_2425_g01/core/tools/params.dart';

class ResetService {
  static Future<void> resetDatabase() async {
    final token = Params.getValue('token');
    if (token == null) {
      throw Exception("Not authenticated");
    }

    final url = Uri.parse('http://localhost:3000/rpc/reset_database'); 

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception("Failed to reset database: ${response.body}");
    }
  }
}
