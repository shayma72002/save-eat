import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:save_eat/data/profile_user_model.dart';

class FirestoreService {
  static const String usersCollection = 'users';

  static Future<void> saveUserData(
    Map<String, dynamic> userData,
    String userId,
  ) async {
    await FirebaseFirestore.instance
        .collection(usersCollection)
        .doc(userId)
        .set(userData);
  }

  static Future<ProfileUserModel> fetchUserData(String userId) async {
    DocumentSnapshot doc =
        await FirebaseFirestore.instance
            .collection(usersCollection)
            .doc(userId)
            .get();

    if (doc.exists) {
      var data = doc.data() as Map<String, dynamic>;
      return ProfileUserModel.fromJson(data);
    } else {
      throw Exception("User data not found");
    }
  }

  static Future<void> updateUserData(
    ProfileUserModel newProfileModel,
    String userId,
  ) async {
    await FirebaseFirestore.instance
        .collection(usersCollection)
        .doc(userId)
        .update(newProfileModel.toMap());
  }
}
