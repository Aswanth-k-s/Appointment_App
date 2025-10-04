import 'dart:convert';
import 'package:http/http.dart' as http;

import '../domain/repositories/patient_repository.dart';

class PatientRepositoryImpl implements PatientRepository {
  static const String baseUrl = "https://flutter-amr.noviindus.in/api/";

  @override
  Future<List<Map<String, dynamic>>> getPatients(String token) async {
    final url = Uri.parse("${baseUrl}PatientList");
    try {
      print("Sending token: Bearer $token");
      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map && data.containsKey("patient")) {
          return List<Map<String, dynamic>>.from(data["patient"]);
        } else {
          return [];
        }
      } else {
        return [];
      }
    } catch (e) {
      print("Error fetching patients: $e");
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getBranches(String token) async {
    final url = Uri.parse("${baseUrl}BranchList");
    try {
      final res = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );
      final body = jsonDecode(res.body);
      if (res.statusCode == 200 && body is List) {
        return List<Map<String, dynamic>>.from(body);
      } else if (res.statusCode == 200 &&
          body is Map &&
          body.containsKey('branch')) {
        return List<Map<String, dynamic>>.from(body['branch']);
      }
      return [];
    } catch (e) {
      print("Error getBranches: $e");
      return [];
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getTreatments(String token) async {
    final url = Uri.parse("${baseUrl}TreatmentList");
    try {
      final res = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );
      final body = jsonDecode(res.body);
      if (res.statusCode == 200 && body is List) {
        return List<Map<String, dynamic>>.from(body);
      } else if (res.statusCode == 200 &&
          body is Map &&
          body.containsKey('treatment')) {
        return List<Map<String, dynamic>>.from(body['treatment']);
      }
      return [];
    } catch (e) {
      print("Error getTreatments: $e");
      return [];
    }
  }

  @override
  Future<Map<String, dynamic>?> registerPatient({
    required String token,
    required Map<String, String> fields,
  }) async {
    final uri = Uri.parse("${baseUrl}PatientUpdate");
    try {
      final request = http.MultipartRequest('POST', uri);
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      fields.forEach((k, v) {
        request.fields[k] = v;
      });

      final streamed = await request.send();
      final res = await http.Response.fromStream(streamed);

      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      } else {
        return null;
      }
    } catch (e) {
      print("Error registerPatient: $e");
      return null;
    }
  }
}
