import 'package:get/get.dart';
import '../../../data/auth_repository_impl.dart';
import '../pages/home_page.dart';

class AuthController extends GetxController {
  final _repo = AuthRepositoryImpl();
  var isLoading = false.obs;
  var token = "".obs;

  Future<void> login(String username, String password) async {
    isLoading.value = true;
    final result = await _repo.login(username, password);
    isLoading.value = false;

    if (result != null) {
      token.value = result;
      Get.snackbar("Success", "Login successful");

      Get.offAll(() => HomePage());
    } else {
      Get.snackbar("Error", "Invalid username or password");
    }
  }
}
