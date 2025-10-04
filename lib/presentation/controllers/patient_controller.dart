import 'package:get/get.dart';
import '../../../data/patient_repository_impl.dart';

class PatientController extends GetxController {
  final _repo = PatientRepositoryImpl();

  var patients = <Map<String, dynamic>>[].obs;
  var filteredPatients = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var searchQuery = ''.obs;
  var sortOption = 'Date'.obs;

  @override
  void onInit() {
    super.onInit();

    ever(sortOption, (_) => applyFilters());
    ever(searchQuery, (_) => applyFilters());
  }

  Future<void> fetchPatients(String token) async {
    isLoading.value = true;
    try {
      final result = await _repo.getPatients(token);
      patients.assignAll(result);
      applyFilters();
    } catch (e) {
    } finally {
      isLoading.value = false;
    }
  }

  void applyFilters() {
    final q = searchQuery.value.trim().toLowerCase();

    List<Map<String, dynamic>> temp;
    if (q.isEmpty) {
      temp = List<Map<String, dynamic>>.from(patients);
    } else {
      temp = patients.where((p) {
        final name = (p['name'] ?? '').toString().toLowerCase();
        final patientDetails = p['patientdetails_set'];
        String treatment = '';

        if (patientDetails != null &&
            patientDetails is List &&
            patientDetails.isNotEmpty) {
          treatment = (patientDetails[0]['treatment_name'] ?? '')
              .toString()
              .toLowerCase();
        }
        return name.contains(q) || treatment.contains(q);
      }).toList();
    }

    if (sortOption.value == 'Name') {
      temp.sort((a, b) {
        final na = (a['name'] ?? '').toString();
        final nb = (b['name'] ?? '').toString();
        return na.compareTo(nb);
      });
    } else {
      temp.sort((a, b) {
        DateTime da =
            DateTime.tryParse((a['date_nd_time'] ?? '').toString()) ??
            DateTime(1970);
        DateTime db =
            DateTime.tryParse((b['date_nd_time'] ?? '').toString()) ??
            DateTime(1970);
        return da.compareTo(db);
      });
    }

    filteredPatients.assignAll(temp);
  }
}
