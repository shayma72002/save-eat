import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:save_eat/cubit/auth_states.dart';
import 'package:save_eat/data/firestore_service.dart';
import 'package:save_eat/presentation/screens/login_screen.dart';
import 'package:save_eat/presentation/widgets/bezierContainer.dart';
import '../../cubit/auth_cubit.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final TextEditingController emailCont = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  Widget _backButton() {
    return InkWell(
      onTap: () => Navigator.pop(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: const [
            Icon(Icons.keyboard_arrow_left, color: Colors.black),
            SizedBox(width: 4),
            Text(
              'Back',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _title() {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: 'Save',
        style: GoogleFonts.poppins(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.green,
        ),
        children: const [
          TextSpan(text: 'Eat', style: TextStyle(color: Colors.black)),
          TextSpan(text: ' 🍃', style: TextStyle(color: Color(0xffe46b10))),
        ],
      ),
    );
  }

  Widget _entryField(
    String title,
    TextEditingController controller, {
    bool isPassword = false,
    String? Function(String?)? validate,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            obscureText: isPassword,
            validator: validate,
            decoration: InputDecoration(
              border: InputBorder.none,
              fillColor: const Color(0xfff3f3f4),
              filled: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _submitButton(AuthStates state) {
    return InkWell(
      onTap: state is AuthLoadingState ? null : () => _signup(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              offset: const Offset(2, 4),
              blurRadius: 5,
              spreadRadius: 2,
            ),
          ],
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xffa8e063), Color(0xff56ab2f)],
          ),
        ),
        child:
            state is AuthLoadingState
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text(
                  'Register Now',
                  style: TextStyle(fontSize: 20, color: Colors.white),
                ),
      ),
    );
  }

  Widget _loginAccountLabel() {
    return InkWell(
      onTap: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LoginScreen()),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 20),
        alignment: Alignment.bottomCenter,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text(
              'Already have an account?',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            SizedBox(width: 10),
            Text(
              'Login',
              style: TextStyle(
                color: Color(0xfff79c4f),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return BlocListener<AuthCubit, AuthStates>(
      listener: (context, state) async {
        if (state is AuthSignupSuccessState) {
          await saveUserData(state.user.uid);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => LoginScreen()),
          );
        } else if (state is AuthErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        body: Container(
          height: height,
          child: Stack(
            children: [
              Positioned(
                top: -height * .15,
                right: -MediaQuery.of(context).size.width * .4,
                child: BezierContainer(),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: height * .18),
                        _title(),
                        const SizedBox(height: 40),
                        _entryField(
                          "Full Name",
                          nameController,
                          validate:
                              (v) => v!.length < 3 ? 'Enter valid name' : null,
                        ),
                        _entryField(
                          "Email",
                          emailCont,
                          validate:
                              (v) => !v!.contains('@') ? 'Invalid email' : null,
                        ),
                        _entryField(
                          "Password",
                          passwordController,
                          isPassword: true,
                          validate:
                              (v) => v!.length < 8 ? 'Weak password' : null,
                        ),
                        _entryField(
                          "Confirm Password",
                          confirmPasswordController,
                          isPassword: true,
                          validate:
                              (v) =>
                                  v == passwordController.text && v!.isNotEmpty
                                      ? null
                                      : 'Passwords must match',
                        ),
                        _entryField(
                          "Phone Number",
                          phoneController,
                          validate:
                              (v) =>
                                  v!.length < 10
                                      ? 'Invalid phone number'
                                      : null,
                        ),
                        const SizedBox(height: 30),
                        BlocBuilder<AuthCubit, AuthStates>(
                          builder: (context, state) => _submitButton(state),
                        ),
                        SizedBox(height: height * .1),
                        _loginAccountLabel(),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(top: 40, left: 0, child: _backButton()),
            ],
          ),
        ),
      ),
    );
  }

  void _signup(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().signup(
        emailCont.text.trim(),
        passwordController.text.trim(),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields correctly'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> saveUserData(String userId) async {
    final userData = {
      'name': nameController.text.trim(),
      'email': emailCont.text.trim(),
      'phone': phoneController.text.trim(),
      'createdAt': DateTime.now().toIso8601String(),
    };

    await FirestoreService.saveUserData(userData, userId);
  }
}
