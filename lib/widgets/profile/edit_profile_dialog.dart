import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/profile_provider.dart';

class EditProfileDialog {
  static Future<void> show({
    required BuildContext context,
  }) async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    final TextEditingController nameController = TextEditingController(
      text: profileProvider.getUserName(),
    );

    final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

    String _translate(String key) {
      if (!isUrdu) {
        switch (key) {
          case 'edit_profile': return 'Edit Profile';
          case 'full_name': return 'Full Name';
          case 'email': return 'Email';
          case 'cancel': return 'Cancel';
          case 'save': return 'Save';
          case 'required_field': return '* Required field';
          case 'only_letters_numbers': return 'Only letters, numbers allowed';
          case 'profile_picture_updated': return 'Profile picture updated!';
          case 'profile_updated': return 'Profile updated successfully!';
          case 'error': return 'Error';
          case 'take_photo': return 'Take Photo';
          case 'choose_gallery': return 'Choose from Gallery';
          default: return key;
        }
      } else {
        switch (key) {
          case 'edit_profile': return 'پروفائل میں ترمیم کریں';
          case 'full_name': return 'مکمل نام';
          case 'email': return 'ای میل';
          case 'cancel': return 'منسوخ کریں';
          case 'save': return 'محفوظ کریں';
          case 'required_field': return '* مطلوبہ فیلڈ';
          case 'only_letters_numbers': return 'صرف حروف، اعداد کی اجازت ہے';
          case 'profile_picture_updated': return 'پروفائل تصویر اپ ڈیٹ ہوگئی!';
          case 'profile_updated': return 'پروفائل کامیابی سے اپ ڈیٹ ہوگیا!';
          case 'error': return 'خرابی';
          case 'take_photo': return 'تصویر لیں';
          case 'choose_gallery': return 'گیلری سے منتخب کریں';
          default: return key;
        }
      }
    }

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.edit_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _translate('edit_profile'),
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF0C5F2C),
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Profile Image
                  Center(
                    child: GestureDetector(
                      onTap: () async {
                        final image = await _pickImage(dialogContext, isDark, isUrdu);
                        if (image != null) {
                          await profileProvider.updateProfileImage(image);
                          if (dialogContext.mounted) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text(_translate('profile_picture_updated')),
                                backgroundColor: const Color(0xFF0C5F2C),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        }
                      },
                      child: Stack(
                        children: [
                          Consumer<ProfileProvider>(
                            builder: (context, provider, child) {
                              return CircleAvatar(
                                radius: 55,
                                backgroundColor: const Color(0xFFE8F5E9),
                                backgroundImage: provider.getProfileImageProvider(),
                                child: provider.getProfileImageProvider() == null
                                    ? const Icon(
                                  Icons.person,
                                  size: 55,
                                  color: Color(0xFF0C5F2C),
                                )
                                    : null,
                              );
                            },
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Color(0xFF0C5F2C),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Name Field with Validation
                  TextFormField(
                    controller: nameController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return _translate('required_field');
                      }
                      final RegExp nameRegex = RegExp(r'^[a-zA-Z0-9\s]+$');
                      if (!nameRegex.hasMatch(value)) {
                        return _translate('only_letters_numbers');
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: _translate('full_name'),
                      labelStyle: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF0C5F2C)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF0C5F2C), width: 2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.red, width: 1),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.red, width: 2),
                      ),
                      filled: true,
                      fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.grey[50],
                      errorStyle: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.red,
                      ),
                    ),
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Email Field (Read-only)
                  TextFormField(
                    controller: TextEditingController(text: profileProvider.getUserEmail()),
                    enabled: false,
                    decoration: InputDecoration(
                      labelText: _translate('email'),
                      labelStyle: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      prefixIcon: const Icon(Icons.email_outlined, color: Colors.grey),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.grey[50],
                    ),
                    style: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: Text(
                _translate('cancel'),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : Colors.grey[600],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  Navigator.of(dialogContext).pop();
                  try {
                    await profileProvider.updateProfileName(nameController.text.trim());
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(_translate('profile_updated')),
                          backgroundColor: Colors.green,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${_translate('error')}: ${e.toString()}'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0C5F2C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: Text(
                _translate('save'),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static Future<File?> _pickImage(BuildContext context, bool isDark, bool isUrdu) async {
    final ImagePicker picker = ImagePicker();

    String _translate(String key) {
      if (!isUrdu) {
        switch (key) {
          case 'take_photo': return 'Take Photo';
          case 'choose_gallery': return 'Choose from Gallery';
          default: return key;
        }
      } else {
        switch (key) {
          case 'take_photo': return 'تصویر لیں';
          case 'choose_gallery': return 'گیلری سے منتخب کریں';
          default: return key;
        }
      }
    }

    final File? image = await showModalBottomSheet<File>(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF0C5F2C)),
                title: Text(_translate('take_photo')),
                onTap: () async {
                  final XFile? picked = await picker.pickImage(
                    source: ImageSource.camera,
                    maxWidth: 512,
                    maxHeight: 512,
                    imageQuality: 85,
                  );
                  if (picked != null) {
                    Navigator.pop(context, File(picked.path));
                  } else {
                    Navigator.pop(context);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFF0C5F2C)),
                title: Text(_translate('choose_gallery')),
                onTap: () async {
                  final XFile? picked = await picker.pickImage(
                    source: ImageSource.gallery,
                    maxWidth: 512,
                    maxHeight: 512,
                    imageQuality: 85,
                  );
                  if (picked != null) {
                    Navigator.pop(context, File(picked.path));
                  } else {
                    Navigator.pop(context);
                  }
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );

    return image;
  }
}