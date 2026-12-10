
import 'package:get/get.dart';

class UserController extends GetxController {
  final RxString userName = 'User'.obs;
  final RxString userRole = ''.obs;
  final RxString userUid = ''.obs;

  void setUserData({
    required String name,
    required String role,
    required String uid,
  }) {
    userName.value = name;
    userRole.value = role;
    this.userUid.value = uid;
  }

  bool get isClient => userRole.value == 'client';
  bool get isTherapist => userRole.value == 'therapist';
}
