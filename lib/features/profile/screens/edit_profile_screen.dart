import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:flutter_basic/features/auth/provider/auth_provider.dart';
import 'package:flutter_basic/core/services/image_upload_service.dart';
import 'package:flutter_basic/core/widgets/logged_in_user_avatar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen();

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final imagePicker = ImagePicker();
  final imageUploadService = ImageUploadService();

  late final TextEditingController usernameController;
  late final TextEditingController firstNameController;
  late final TextEditingController lastNameController;
  late final TextEditingController bioController;

  XFile? selectedImage;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    final auth = context.read<AuthProvider>();

    usernameController = TextEditingController(text: auth.userName);
    firstNameController = TextEditingController(text: auth.firstName);
    lastNameController = TextEditingController(text: auth.lastName);
    bioController = TextEditingController(text: auth.bio);
  }

  Future<void> chooseProfileImage() async {
    final image = await imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    setState(() {
      selectedImage = image;
    });
  }

  Future<void> saveProfile() async {
    setState(() {
      isSaving = true;
    });

    try {
      final auth = context.read<AuthProvider>();
      String? imageUrl = auth.profileImage;

      if (selectedImage != null) {
        imageUrl = await imageUploadService.uploadImage(
          fileName: selectedImage!.name,
          filePath: selectedImage!.path,
        );
      }

      if (!mounted) return;

      final success = await auth.updateProfile(
        newUserName: usernameController.text.trim(),
        newFirstName: firstNameController.text.trim(),
        newLastName: lastNameController.text.trim(),
        newBio: bioController.text.trim(),
        newProfileImage: imageUrl,
      );

      if (!mounted) return;

      if (success) {
        Navigator.pop(context, true);
      } else {
        showMessage(auth.errorMessage ?? 'Could not update profile');
      }
    } catch (_) {
      if (mounted) showMessage('Could not update profile');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    usernameController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Color(0xFF111827)),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            color: Color(0xFF111827),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Form(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: GestureDetector(
                    onTap: isSaving ? null : chooseProfileImage,
                    child: Stack(
                      children: [
                        if (selectedImage != null)
                          CircleAvatar(
                            radius: 55,
                            backgroundColor: const Color(0xFFF3F4F6),
                            backgroundImage: FileImage(
                              File(selectedImage!.path),
                            ),
                          )
                        else
                          UserProfileAvatar(
                            radius: 55,
                            profileImage: auth.profileImage,
                            initials: auth.initials,
                          ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: const Color(0xFF359DFF),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: const Icon(
                              Icons.camera_alt_outlined,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'Change profile photo',
                    style: TextStyle(
                      color: Color(0xFF111827),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                buildTextField(
                  controller: usernameController,
                  label: 'Username',
                  icon: Icons.alternate_email,
                  enabled: !isSaving,
                ),
                const SizedBox(height: 16),
                buildTextField(
                  controller: firstNameController,
                  label: 'First name',
                  icon: Icons.person_outline,
                  enabled: !isSaving,
                ),
                const SizedBox(height: 16),
                buildTextField(
                  controller: lastNameController,
                  label: 'Last name',
                  icon: Icons.person_outline,
                  enabled: !isSaving,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: bioController,
                  enabled: !isSaving,
                  minLines: 2,
                  maxLines: 4,
                  maxLength: 160,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    labelText: 'Bio',
                    hintText: 'Tell people a little about yourself',
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xFF359DFF),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Builder(
                  builder: (formContext) => SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () {
                              if (Form.of(formContext).validate()) {
                                saveProfile();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF359DFF),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.4,
                              ),
                            )
                          : const Text(
                              'Save changes',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool enabled,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF359DFF), width: 1.5),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter your $label';
        }

        return null;
      },
    );
  }
}
