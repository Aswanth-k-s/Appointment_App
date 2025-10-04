import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  static const String baseUrl = "https://flutter-amr.noviindus.in/api/";

  @override
  Future<String?> login(String username, String password) async {
    final url = Uri.parse("${baseUrl}Login");
    try {
      final response = await http.post(
        url,
        body: {"username": username, "password": password},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["token"];
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }
}
