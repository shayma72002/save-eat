import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:save_eat/data/firestore_service.dart';
import 'package:save_eat/data/profile_user_model.dart';
import 'profile_states.dart';

class ProfileCubit extends Cubit<ProfileStates> {
  ProfileCubit() : super(ProfileInitialState());

  static ProfileCubit get(context) => BlocProvider.of(context);

  Future<void> fetchUserData() async {
    emit(ProfileLoadingState());
    try {
      final userModel = await FirestoreService.fetchUserData(
        FirebaseAuth.instance.currentUser!.uid,
      );
      emit(ProfileSuccessState(userModel));
    } catch (e) {
      emit(ProfileErrorState(e.toString()));
    }
  }

  Future<void> updateProfile(ProfileUserModel model) async {
    emit(ProfileLoadingState());
    try {
      await FirestoreService.updateUserData(
        model,
        FirebaseAuth.instance.currentUser!.uid,
      );
      emit(ProfileUpdatedState(model));
    } catch (e) {
      emit(ProfileErrorState(e.toString()));
    }
  }
}
