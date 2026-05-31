import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/profile_provider.dart';
import 'edit_profile_dialog.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  String t(BuildContext context, String key) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: true);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    if (!isUrdu) {
      switch (key) {
        case 'profileInformation': return 'Profile Information';
        case 'name': return 'Name';
        case 'email': return 'Email';
        case 'close': return 'Close';
        case 'editProfile': return 'Edit Profile';
        case 'welcomeBack': return 'Welcome back,';
        case 'tapToViewProfile': return 'Tap to view profile info';
        default: return key;
      }
    } else {
      switch (key) {
        case 'profileInformation': return 'پروفائل کی معلومات';
        case 'name': return 'نام';
        case 'email': return 'ای میل';
        case 'close': return 'بند کریں';
        case 'editProfile': return 'پروفائل میں ترمیم کریں';
        case 'welcomeBack': return 'خوش آمدید،';
        case 'tapToViewProfile': return 'پروفائل کی معلومات دیکھنے کے لیے تھپتھپائیں';
        default: return key;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, child) {
        final userName = profileProvider.getUserName();

        return GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                title: Text(
                  t(context, 'profileInformation'),
                  style: GoogleFonts.poppins(
                    color: isDark ? Colors.white : const Color(0xFF0C5F2C),
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Consumer<ProfileProvider>(
                        builder: (context, profileProvider, child) {
                          return CircleAvatar(
                            radius: 40,
                            backgroundColor: const Color(0xFFE8F5E9),
                            backgroundImage: profileProvider.getProfileImageProvider(),
                            child: profileProvider.getProfileImageProvider() == null
                                ? const Icon(Icons.person, size: 40, color: Color(0xFF0C5F2C))
                                : null,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 15),
                    ListTile(
                      leading: Icon(Icons.person, color: const Color(0xFF0C5F2C)),
                      title: Text(
                        t(context, 'name'),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      subtitle: Text(
                        userName,
                        style: TextStyle(
                          color: isDark ? Colors.grey[300] : Colors.grey[700],
                        ),
                      ),
                    ),
                    ListTile(
                      leading: Icon(Icons.email, color: const Color(0xFF0C5F2C)),
                      title: Text(
                        t(context, 'email'),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      subtitle: Text(
                        profileProvider.getUserEmail(),
                        style: TextStyle(
                          color: isDark ? Colors.grey[300] : Colors.grey[700],
                        ),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      t(context, 'close'),
                      style: TextStyle(
                        color: isDark ? Colors.white70 : const Color(0xFF0C5F2C),
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      EditProfileDialog.show(context: context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0C5F2C),
                    ),
                    child: Text(t(context, 'editProfile'), style: const TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0C5F2C), Color(0xFF4CAF50)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.3),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Row(
              children: [
                Consumer<ProfileProvider>(
                  builder: (context, provider, child) {
                    return CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                      backgroundImage: provider.getProfileImageProvider(),
                      child: provider.getProfileImageProvider() == null
                          ? Icon(
                        Icons.person_rounded,
                        size: 30,
                        color: const Color(0xFF0C5F2C),
                      )
                          : null,
                    );
                  },
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t(context, 'welcomeBack'),
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        userName,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        t(context, 'tapToViewProfile'),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white70,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    EditProfileDialog.show(context: context);
                  },
                  icon: const Icon(Icons.edit_rounded, color: Colors.white),
                  tooltip: t(context, 'editProfile'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}