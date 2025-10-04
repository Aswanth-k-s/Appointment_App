abstract class PatientRepository {
  Future<List<Map<String, dynamic>>> getPatients(String token);
  Future<List<Map<String, dynamic>>> getBranches(String token);
  Future<List<Map<String, dynamic>>> getTreatments(String token);
  Future<Map<String, dynamic>?> registerPatient({
    required String token,
    required Map<String, String> fields,
  });
}
