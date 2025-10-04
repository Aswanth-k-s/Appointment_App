import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/widgets/custom_text.dart';
import '../../core/widgets/custom_textfield.dart';
import '../controllers/auth_controller.dart';

class LoginPage extends StatelessWidget {
  final AuthController controller = Get.put(AuthController());
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  'assets/images/Frame 176.png',
                  fit: BoxFit.fitWidth,
                  width: double.infinity,
                ),

                Image.asset(
                  'assets/images/Layer_1-2.png',
                  width: 200,
                  height: 100,
                ),
              ],
            ),
            SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: 'Login Or Register To Book\nYour Appointments',
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                  ),

                  SizedBox(height: 40),

                  CustomTextField(
                    controller: usernameController,
                    label: 'Email',
                    hint: 'Enter Your Email',
                  ),
                  SizedBox(height: 10),
                  CustomTextField(
                    controller: passwordController,
                    label: 'Password',
                    hint: 'Enter Password',
                    obscureText: true,
                  ),
                  SizedBox(height: 60),
                  Obx(
                    () => controller.isLoading.value
                        ? Center(child: const CircularProgressIndicator())
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF006837),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: () {
                                controller.login(
                                  usernameController.text.trim(),
                                  passwordController.text.trim(),
                                );
                              },
                              child: const Text(
                                "Login",
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                  ),

                  const SizedBox(height: 20),
                  Text.rich(
                    TextSpan(
                      text:
                          'By creating or logging into an account you are agreeing with our ',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                      children: [
                        TextSpan(
                          text: 'Terms and Conditions ',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: 'and ',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
