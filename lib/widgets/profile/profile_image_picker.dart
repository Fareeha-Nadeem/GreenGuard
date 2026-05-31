import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';

class ProfileImagePicker {
  static Future<File?> show({
    required BuildContext context,
  }) async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';
    final ImagePicker picker = ImagePicker();
    File? selectedImage;

    String _translate(String key) {
      if (!isUrdu) {
        switch (key) {
          case 'change_profile_picture': return 'Change Profile Picture';
          case 'choose_new_photo': return 'Choose a new photo for your profile';
          case 'take_photo': return 'Take Photo';
          case 'use_camera': return 'Use your camera to take a new photo';
          case 'choose_gallery': return 'Choose from Gallery';
          case 'select_from_gallery': return 'Select a photo from your gallery';
          default: return key;
        }
      } else {
        switch (key) {
          case 'change_profile_picture': return 'پروفائل تصویر تبدیل کریں';
          case 'choose_new_photo': return 'اپنے پروفائل کے لیے نئی تصویر منتخب کریں';
          case 'take_photo': return 'تصویر لیں';
          case 'use_camera': return 'نئی تصویر لینے کے لیے اپنا کیمرہ استعمال کریں';
          case 'choose_gallery': return 'گیلری سے منتخب کریں';
          case 'select_from_gallery': return 'اپنی گیلری سے تصویر منتخب کریں';
          default: return key;
        }
      }
    }

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 50,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0C5F2C).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Color(0xFF0C5F2C),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _translate('change_profile_picture'),
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : const Color(0xFF0C5F2C),
                            ),
                          ),
                          Text(
                            _translate('choose_new_photo'),
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Options
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C5F2C).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.camera_alt, color: Color(0xFF0C5F2C), size: 24),
                ),
                title: Text(
                  _translate('take_photo'),
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  _translate('use_camera'),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    final XFile? image = await picker.pickImage(
                      source: ImageSource.camera,
                      maxWidth: 512,
                      maxHeight: 512,
                      imageQuality: 85,
                    );
                    if (image != null) {
                      selectedImage = File(image.path);
                    }
                  } catch (e) {
                    debugPrint('Error picking image: $e');
                  }
                },
              ),

              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C5F2C).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.photo_library, color: Color(0xFF0C5F2C), size: 24),
                ),
                title: Text(
                  _translate('choose_gallery'),
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  _translate('select_from_gallery'),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    final XFile? image = await picker.pickImage(
                      source: ImageSource.gallery,
                      maxWidth: 512,
                      maxHeight: 512,
                      imageQuality: 85,
                    );
                    if (image != null) {
                      selectedImage = File(image.path);
                    }
                  } catch (e) {
                    debugPrint('Error picking image: $e');
                  }
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );

    return selectedImage;
  }
}