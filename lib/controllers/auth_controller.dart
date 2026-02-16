import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:my_assistant/screens/app_shell.dart';
import 'package:my_assistant/screens/login_screen.dart';

class AuthController extends GetxController {
  static AuthController get instance => Get.find<AuthController>();
  
  late Rx<User?> _user;
  FirebaseAuth auth = FirebaseAuth.instance;

  @override
  void onReady() {
    super.onReady();
    _user = Rx<User?>(auth.currentUser);
    _user.bindStream(auth.userChanges());
    ever(_user, _initialScreen);
  }

  _initialScreen(User? user) async {
    // Add a small delay to ensure GetMaterialApp is fully mounted and splash is shown
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (user == null) {
      Get.offAll(() => LoginScreen());
    } else {
      Get.offAll(() => AppShell());
    }
  }

  void login(String email, String password) async {
    try {
      await auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      Get.snackbar("About Login", "Login message",
          snackPosition: SnackPosition.BOTTOM,
          titleText: const Text("Login failed", style: TextStyle(color: Colors.white)),
          messageText: Text(e.toString(), style: const TextStyle(color: Colors.white)));
    }
  }

  void register(String email, String password) async {
    try {
      await auth.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      Get.snackbar("About User", "User message",
          snackPosition: SnackPosition.BOTTOM,
          titleText: const Text("Account creation failed", style: TextStyle(color: Colors.white)),
          messageText: Text(e.toString(), style: const TextStyle(color: Colors.white)));
    }
  }

  void logout() async {
    await auth.signOut();
  }
}
