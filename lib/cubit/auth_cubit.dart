import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:save_eat/cubit/auth_states.dart';
import 'package:save_eat/data/firebase_auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthCubit extends Cubit<AuthStates> {
  AuthCubit() : super(AuthInitialState());

  checkIfLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('userEmail');
    if (FirebaseAuth.instance.currentUser != null &&
        email != null &&
        email.isNotEmpty) {
      emit(AuthSuccessState(FirebaseAuth.instance.currentUser!));
    }
  }

  login(String email, String password) async {
    emit(AuthLoadingState());
    try {
      var credentials = await FirebaseAuthService.login(email, password);
      emit(AuthSuccessState(credentials!.user!));
    } catch (e) {
      emit(AuthErrorState(e.toString()));
      return;
    }
  }

  signup(String email, String password) async {
    emit(AuthLoadingState());
    try {
      var credentials = await FirebaseAuthService.signup(email, password);
      emit(AuthSignupSuccessState(credentials!.user!));
    } catch (e) {
      emit(AuthErrorState(e.toString()));
      return;
    }
  }

  Future<void> logout() async {
    emit(AuthLoadingState());
    try {
      await FirebaseAuthService.logout();
      emit(AuthInitialState());
    } catch (e) {
      emit(AuthErrorState(e.toString()));
    }
  }

  updateUserName(String name) async {
    emit(AuthLoadingState());
    await FirebaseAuth.instance.currentUser?.updateDisplayName(name);
    emit(AuthSuccessState(FirebaseAuth.instance.currentUser!));
  }
}
