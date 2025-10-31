import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:save_eat/cubit/auth_cubit.dart';
import 'package:save_eat/cubit/profile_cubit.dart';
import 'package:save_eat/cubit/profile_states.dart';
import 'package:save_eat/data/profile_user_model.dart';
import 'package:save_eat/presentation/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _imageUrlCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _addressCtrl = TextEditingController();
    _imageUrlCtrl = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileCubit>().fetchUserData();
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Profile',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.black87),
            onPressed: () {
              final state = context.read<ProfileCubit>().state;
              if (state is ProfileSuccessState) {
                _fillControllersFromModel(state.user);
              }
              _showEditDialog();
            },
          ),
        ],
      ),
      body: BlocConsumer<ProfileCubit, ProfileStates>(
        listener: (context, state) {
          if (state is ProfileUpdatedState) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Profile updated')));
          } else if (state is ProfileErrorState) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Error: ${state.error}')));
          }
        },
        builder: (context, state) {
          if (state is ProfileLoadingState) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ProfileSuccessState) {
            final user = state.user;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => _showEditImageDialog(user.imageUrl),
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey.shade300,
                      backgroundImage:
                          user.imageUrl.isNotEmpty
                              ? NetworkImage(user.imageUrl)
                              : const AssetImage(
                                    'assets/images/default_profile.png',
                                  )
                                  as ImageProvider,
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          padding: const EdgeInsets.all(4),
                          child: const Icon(
                            Icons.link,
                            size: 18,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    user.name,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildProfileTile(
                    icon: Icons.person_outline,
                    label: user.name,
                  ),
                  _buildProfileTile(
                    icon: Icons.email_outlined,
                    label: user.email,
                  ),
                  _buildProfileTile(
                    icon: Icons.phone_outlined,
                    label: user.phone,
                  ),
                  _buildProfileTile(
                    icon: Icons.location_on_outlined,
                    label: user.address,
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () async {
                      await context.read<AuthCubit>().logout();
                      SharedPreferences prefs =
                          await SharedPreferences.getInstance();
                      await prefs.remove('userEmail');
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => LoginScreen()),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          'Log Out',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.redAccent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else if (state is ProfileErrorState) {
            return Center(child: Text('Error: ${state.error}'));
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
    );
  }

  Widget _buildProfileTile({
    required IconData icon,
    required String label,
    bool isArrow = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.black54),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(fontSize: 15, color: Colors.black87),
            ),
          ),
          if (isArrow)
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.black38,
            ),
        ],
      ),
    );
  }

  void _fillControllersFromModel(ProfileUserModel model) {
    _nameCtrl.text = model.name;
    _emailCtrl.text = model.email;
    _phoneCtrl.text = model.phone;
    _addressCtrl.text = model.address;
    _imageUrlCtrl.text = model.imageUrl;
  }

  void _showEditDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildField(controller: _nameCtrl, hint: 'Name'),
                  const SizedBox(height: 10),
                  _buildField(controller: _emailCtrl, hint: 'Email'),
                  const SizedBox(height: 10),
                  _buildField(controller: _phoneCtrl, hint: 'Phone'),
                  const SizedBox(height: 10),
                  _buildField(controller: _addressCtrl, hint: 'Address'),
                  const SizedBox(height: 10),
                  _buildField(controller: _imageUrlCtrl, hint: 'Image URL'),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            BlocBuilder<ProfileCubit, ProfileStates>(
              builder: (context, state) {
                final isLoading = state is ProfileLoadingState;
                return ElevatedButton(
                  onPressed:
                      isLoading
                          ? null
                          : () {
                            if (_formKey.currentState!.validate()) {
                              final updated = ProfileUserModel(
                                name: _nameCtrl.text.trim(),
                                email: _emailCtrl.text.trim(),
                                phone: _phoneCtrl.text.trim(),
                                address: _addressCtrl.text.trim(),
                                imageUrl: _imageUrlCtrl.text.trim(),
                              );
                              context.read<ProfileCubit>().updateProfile(
                                updated,
                              );
                              Navigator.pop(context);
                            }
                          },
                  child:
                      isLoading
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Text('Save'),
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _showEditImageDialog(String currentUrl) {
    _imageUrlCtrl.text = currentUrl;
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Change Profile Picture'),
            content: _buildField(controller: _imageUrlCtrl, hint: 'Image URL'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final updated = ProfileUserModel(
                    name: _nameCtrl.text,
                    email: _emailCtrl.text,
                    phone: _phoneCtrl.text,
                    address: _addressCtrl.text,
                    imageUrl: _imageUrlCtrl.text,
                  );
                  context.read<ProfileCubit>().updateProfile(updated);
                  Navigator.pop(context);
                },
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
