import 'package:save_eat/data/profile_user_model.dart';

abstract class ProfileStates {}

class ProfileInitialState extends ProfileStates {}

class ProfileLoadingState extends ProfileStates {}

class ProfileSuccessState extends ProfileStates {
  final ProfileUserModel user;
  ProfileSuccessState(this.user);
}

class ProfileErrorState extends ProfileStates {
  final String error;
  ProfileErrorState(this.error);
}

class ProfileUpdatedState extends ProfileStates {
  final ProfileUserModel user;
  ProfileUpdatedState(this.user);
}
