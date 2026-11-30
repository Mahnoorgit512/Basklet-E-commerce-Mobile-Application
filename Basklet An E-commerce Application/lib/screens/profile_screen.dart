
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/api_config.dart';
import 'my_orders_screen.dart';
import '../screens/addresses_screen.dart';
import '../screens/payment_methods_screen.dart';
import '../screens/help_support_screen.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userName = '';
  String userEmail = '';
  String? profileImage;

  bool isLoadingProfile = true;
  bool isUploadingImage = false;
  String? profileError;

  final ImagePicker imagePicker = ImagePicker();

  final Color purple = const Color(0xFF7C3DB5);
  final Color darkPurple = const Color(0xFF54218B);
  final Color lavender = const Color(0xFFF0E5FF);
  final Color background = const Color(0xFFFBF9FE);
  final Color borderColor = const Color(0xFFDCC5F2);
  final Color muted = const Color(0xFF81758F);

  String get userInitial {
    if (userName.trim().isNotEmpty) {
      return userName.trim()[0].toUpperCase();
    }

    if (userEmail.trim().isNotEmpty) {
      return userEmail.trim()[0].toUpperCase();
    }

    return '?';
  }

  String get displayName {
    return userName.trim().isNotEmpty
        ? userName
        : 'Basklet User';
  }

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // LOAD ACTUAL LOGGED-IN USER
  Future<void> loadProfile() async {
    if (mounted) {
      setState(() {
        isLoadingProfile = true;
        profileError = null;
      });
    }

    try {
      final user = await AuthService.getCurrentUser();

      if (!mounted) return;

      setState(() {
        userName = user['full_name']?.toString() ?? '';
        userEmail = user['email']?.toString() ?? '';
        profileImage = user['profile_image']?.toString();
        isLoadingProfile = false;
        profileError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingProfile = false;
        profileError = e.toString();
      });
    }
  }

  // PICK AND UPLOAD PROFILE IMAGE
  Future<void> chooseAvatar() async {
    if (isUploadingImage) return;

    try {
      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (image == null) return;

      if (!mounted) return;

      setState(() {
        isUploadingImage = true;
      });

      final result = await AuthService.uploadProfileImage(
        image: image,
      );

      if (!mounted) return;

      setState(() {
        profileImage = result['profile_image']?.toString();
        isUploadingImage = false;
      });

      showMessage('Profile picture updated successfully!');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUploadingImage = false;
      });

      showMessage(
        'Unable to upload image. Please try again.',
      );
    }
  }

  // PROFILE AVATAR
  Widget buildProfileAvatar() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: borderColor,
          width: 2,
        ),
      ),
      child: CircleAvatar(
        radius: 43,
        backgroundColor: lavender,
        child: ClipOval(
          child: SizedBox(
            width: 86,
            height: 86,
            child: profileImage != null &&
                profileImage!.trim().isNotEmpty
                ? Image.network(
              ApiConfig.getImageUrl(profileImage),
              fit: BoxFit.cover,
              width: 86,
              height: 86,
              errorBuilder: (context, error, stackTrace) {
                return buildInitialAvatar();
              },
            )
                : buildInitialAvatar(),
          ),
        ),
      ),
    );
  }

  Widget buildInitialAvatar() {
    return Container(
      width: 86,
      height: 86,
      alignment: Alignment.center,
      color: lavender,
      child: Text(
        userInitial,
        style: TextStyle(
          fontSize: 35,
          fontWeight: FontWeight.bold,
          color: purple,
        ),
      ),
    );
  }

  // EDIT PROFILE
  void editProfile() {
    final nameController = TextEditingController(text: userName);
    final emailController = TextEditingController(text: userEmail);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: borderColor),
          ),
          title: Text(
            'Edit Profile',
            style: TextStyle(
              color: darkPurple,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(
                      Icons.person_outline,
                      color: purple,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: purple,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      color: purple,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: purple,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(color: muted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                if (nameController.text.trim().isEmpty ||
                    emailController.text.trim().isEmpty) {
                  return;
                }

                setState(() {
                  userName = nameController.text.trim();
                  userEmail = emailController.text.trim();
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile updated successfully'),
                  ),
                );
              },
              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    ).then((_) {
      nameController.dispose();
      emailController.dispose();
    });
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ABOUT BASKLET
  void showAbout() {
    showModalBottomSheet(
      context: context,
      backgroundColor: background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 38,
                backgroundColor: lavender,
                child: Icon(
                  Icons.shopping_bag_rounded,
                  color: purple,
                  size: 40,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'BASKLET',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: darkPurple,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your shopping companion',
                style: TextStyle(
                  fontSize: 15,
                  color: muted,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Discover products, explore categories and enjoy a convenient shopping experience with Basklet.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: muted,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Version 1.0.0',
                style: TextStyle(
                  color: muted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  // SUPPORT
  void showSupport() {
    showModalBottomSheet(
      context: context,
      backgroundColor: background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Help & Support',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: darkPurple,
                ),
              ),
              const SizedBox(height: 18),
              ListTile(
                leading: Icon(
                  Icons.shopping_bag_outlined,
                  color: purple,
                ),
                title: const Text('Shopping Help'),
                subtitle: const Text(
                  'Information about shopping on Basklet',
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.local_shipping_outlined,
                  color: purple,
                ),
                title: const Text('Delivery Information'),
                subtitle: const Text(
                  'Delivery details and order assistance',
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.contact_support_outlined,
                  color: purple,
                ),
                title: const Text('Customer Support'),
                subtitle: const Text(
                  'Contact support functionality will be connected later',
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  // LOGOUT
  void confirmLogout() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: borderColor),
          ),
          title: Text(
            'Log Out',
            style: TextStyle(
              color: darkPurple,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to log out?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(color: muted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                Navigator.pop(dialogContext);

                await AuthService.logout();

                if (!mounted) return;

                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                      (route) => false,
                );
              },
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );
  }

  // PROFILE OPTION
  Widget profileOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 3,
      ),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: lavender,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: borderColor.withOpacity(0.7),
          ),
        ),
        child: Icon(
          icon,
          color: purple,
          size: 21,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: darkPurple,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: muted,
      ),
    );
  }

  Widget sectionHeading(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: darkPurple,
        ),
      ),
    );
  }

  Widget optionContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor.withOpacity(0.75),
        ),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.07),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(
          'My Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: darkPurple,
            fontSize: 19,
          ),
        ),
        centerTitle: true,
        backgroundColor: background,
        foregroundColor: darkPurple,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: 25,
                horizontal: 18,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white,
                    Color(0xFFF7F0FF),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: borderColor),
                boxShadow: [
                  BoxShadow(
                    color: purple.withOpacity(0.10),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      buildProfileAvatar(),
                      if (isUploadingImage)
                        Container(
                          width: 86,
                          height: 86,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.45),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          ),
                        ),
                    ],
                  ),

                  TextButton.icon(
                    onPressed:
                    isUploadingImage ? null : chooseAvatar,
                    icon: const Icon(
                      Icons.camera_alt_outlined,
                      size: 16,
                    ),
                    label: Text(
                      isUploadingImage
                          ? 'Uploading...'
                          : 'Change Avatar',
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: purple,
                    ),
                  ),

                  const SizedBox(height: 5),

                  if (isLoadingProfile)
                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: CircularProgressIndicator(
                        color: purple,
                      ),
                    )
                  else ...[
                    Text(
                      displayName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: darkPurple,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      userEmail,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: muted,
                        fontSize: 13,
                      ),
                    ),
                    if (profileError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Unable to load profile information.',
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 12,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: loadProfile,
                        icon: const Icon(
                          Icons.refresh,
                          size: 16,
                        ),
                        label: const Text('Retry'),
                        style: TextButton.styleFrom(
                          foregroundColor: purple,
                        ),
                      ),
                    ],
                  ],

                  const SizedBox(height: 17),

                  OutlinedButton.icon(
                    onPressed: editProfile,
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 17,
                    ),
                    label: const Text('Edit Profile'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: purple,
                      side: BorderSide(color: purple),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
            sectionHeading('My Account'),
            const SizedBox(height: 11),

            optionContainer(
              child: Column(
                children: [
                  profileOption(
                    icon: Icons.shopping_bag_outlined,
                    title: 'My Orders',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MyOrdersScreen(),
                        ),
                      );
                    },
                  ),
                  Divider(
                    height: 1,
                    indent: 70,
                    endIndent: 15,
                    color: borderColor.withOpacity(0.55),
                  ),
                  profileOption(
                    icon: Icons.location_on_outlined,
                    title: 'My Addresses',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddressesScreen(),
                        ),
                      );
                    },
                  ),
                  Divider(
                    height: 1,
                    indent: 70,
                    endIndent: 15,
                    color: borderColor.withOpacity(0.55),
                  ),
                  profileOption(
                    icon: Icons.payment_outlined,
                    title: 'Payment Methods',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PaymentMethodsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            sectionHeading('Support'),
            const SizedBox(height: 11),

            optionContainer(
              child: Column(
                children: [
                  profileOption(
                    icon: Icons.help_outline_rounded,
                    title: 'Help & Support',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HelpSupportScreen(),
                        ),
                      );
                    },
                  ),
                  Divider(
                    height: 1,
                    indent: 70,
                    endIndent: 15,
                    color: borderColor.withOpacity(0.55),
                  ),
                  profileOption(
                    icon: Icons.info_outline_rounded,
                    title: 'About Basklet',
                    onTap: showAbout,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: confirmLogout,
                icon: const Icon(
                  Icons.logout_rounded,
                  color: Colors.red,
                ),
                label: const Text(
                  'Log Out',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  side: BorderSide(color: Colors.red.shade200),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),
          ],
        ),
      ),
    );
  }
}
