
import 'package:flutter/material.dart';
import '../services/seller_profile_service.dart';

class SellerBusinessProfileScreen extends StatefulWidget {
  SellerBusinessProfileScreen({super.key});

  @override
  State<SellerBusinessProfileScreen> createState() =>
      _SellerBusinessProfileScreenState();
}

class _SellerBusinessProfileScreenState
    extends State<SellerBusinessProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _businessName = TextEditingController();
  final _ownerName = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _businessType = TextEditingController();
  final _description = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _postalCode = TextEditingController();
  final _taxId = TextEditingController();

  bool isLoading = true;
  bool isSaving = false;
  String status = 'approved';
  String? errorMessage;

  final Color purple = const Color(0xFF7C3DB5);
  final Color darkPurple = const Color(0xFF54218B);
  final Color lavender = const Color(0xFFF0E5FF);
  final Color background = const Color(0xFFFBF9FE);
  final Color borderColor = const Color(0xFFE6D8F2);
  final Color mutedColor = const Color(0xFF81758F);

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    _businessName.dispose();
    _ownerName.dispose();
    _phone.dispose();
    _email.dispose();
    _businessType.dispose();
    _description.dispose();
    _address.dispose();
    _city.dispose();
    _state.dispose();
    _postalCode.dispose();
    _taxId.dispose();
    super.dispose();
  }

  Future<void> loadProfile() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await SellerProfileService.getProfile();

      _businessName.text = data['business_name'] ?? '';
      _ownerName.text = data['owner_name'] ?? '';
      _phone.text = data['phone'] ?? '';
      _email.text = data['business_email'] ?? '';
      _businessType.text = data['business_type'] ?? '';
      _description.text = data['business_description'] ?? '';
      _address.text = data['business_address'] ?? '';
      _city.text = data['city'] ?? '';
      _state.text = data['state'] ?? '';
      _postalCode.text = data['postal_code'] ?? '';
      _taxId.text = data['tax_id'] ?? '';
      status = data['status'] ?? 'approved';
    } catch (e) {
      errorMessage = e.toString();
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      await SellerProfileService.updateProfile(
        data: {
          'business_name': _businessName.text.trim(),
          'owner_name': _ownerName.text.trim(),
          'phone': _phone.text.trim(),
          'business_email': _email.text.trim(),
          'business_type': _businessType.text.trim(),
          'business_description': _description.text.trim(),
          'business_address': _address.text.trim(),
          'city': _city.text.trim(),
          'state': _state.text.trim(),
          'postal_code': _postalCode.text.trim(),
          'tax_id': _taxId.text.trim(),
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Business profile updated successfully'),
          backgroundColor: darkPurple,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update profile: $e'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'approved':
        return const Color(0xFF218653);
      case 'pending':
        return const Color(0xFFD18A19);
      case 'rejected':
        return const Color(0xFFD44848);
      default:
        return purple;
    }
  }

  Widget buildField(
      String label,
      TextEditingController controller, {
        TextInputType keyboardType = TextInputType.text,
        int maxLines = 1,
        bool required = false,
        IconData? icon,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: required
            ? (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label is required';
          }
          return null;
        }
            : null,
        style: const TextStyle(
          color: Color(0xFF342442),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: mutedColor,
            fontSize: 13,
          ),
          prefixIcon: icon != null
              ? Icon(icon, color: purple, size: 20)
              : null,
          filled: true,
          fillColor: const Color(0xFFFCFAFE),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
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
            borderSide: BorderSide(color: purple, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Colors.redAccent,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget sectionHeader(
      String title,
      String subtitle,
      IconData icon,
      ) {
    return Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 16),
      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: lavender,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: purple, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: darkPurple,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSectionCard({
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 19, 16, 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.055),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget buildProfileBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF7C3DB5),
            const Color(0xFF9A64CF),
            const Color(0xFFB58AE0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -25,
            child: Container(
              height: 115,
              width: 115,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.09),
              ),
            ),
          ),
          Positioned(
            right: 38,
            bottom: -40,
            child: Container(
              height: 90,
              width: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.07),
              ),
            ),
          ),
          Row(
            children: [
              Container(
                height: 62,
                width: 62,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.19),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.25),
                  ),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: Colors.white,
                  size: 33,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _businessName,
                  builder: (context, value, child) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'YOUR BUSINESS PROFILE',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            letterSpacing: 1.3,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          value.text.isEmpty
                              ? 'Your Business'
                              : value.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.19),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                height: 7,
                                width: 7,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'STATUS: ${status.toUpperCase()}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildSaveButton() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [purple, const Color(0xFF9A64CF)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.22),
            blurRadius: 13,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isSaving ? null : saveProfile,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          disabledBackgroundColor: purple.withOpacity(0.6),
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: isSaving
            ? const SizedBox(
          height: 23,
          width: 23,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2.5,
          ),
        )
            : const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.save_rounded,
              color: Colors.white,
              size: 21,
            ),
            SizedBox(width: 10),
            Text(
              'Save Changes',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 75,
              width: 75,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEEE),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: Colors.redAccent,
                size: 35,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Unable to load business profile',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF342442),
              ),
            ),
            const SizedBox(height: 9),
            Text(
              errorMessage ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: mutedColor,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: loadProfile,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Business Profile',
          style: TextStyle(
            color: Color(0xFF342442),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: background,
        foregroundColor: darkPurple,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: loadProfile,
            tooltip: 'Refresh profile',
            icon: Icon(
              Icons.refresh_rounded,
              color: purple,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: isLoading
          ? Center(
        child: CircularProgressIndicator(color: purple),
      )
          : errorMessage != null
          ? buildErrorState()
          : Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
          children: [
            buildProfileBanner(),

            sectionHeader(
              'Business Information',
              'Tell customers about your business',
              Icons.store_mall_directory_rounded,
            ),
            buildSectionCard(
              children: [
                buildField(
                  'Business Name',
                  _businessName,
                  required: true,
                  icon: Icons.store_rounded,
                ),
                buildField(
                  'Business Type',
                  _businessType,
                  required: true,
                  icon: Icons.category_rounded,
                ),
                buildField(
                  'Business Description',
                  _description,
                  maxLines: 4,
                  icon: Icons.description_rounded,
                ),
              ],
            ),

            sectionHeader(
              'Owner & Contact Information',
              'Your business contact details',
              Icons.person_outline_rounded,
            ),
            buildSectionCard(
              children: [
                buildField(
                  'Owner Name',
                  _ownerName,
                  required: true,
                  icon: Icons.person_rounded,
                ),
                buildField(
                  'Phone Number',
                  _phone,
                  keyboardType: TextInputType.phone,
                  required: true,
                  icon: Icons.phone_rounded,
                ),
                buildField(
                  'Business Email',
                  _email,
                  keyboardType: TextInputType.emailAddress,
                  required: true,
                  icon: Icons.email_rounded,
                ),
              ],
            ),

            sectionHeader(
              'Business Address',
              'Where your business is located',
              Icons.location_on_outlined,
            ),
            buildSectionCard(
              children: [
                buildField(
                  'Street Address',
                  _address,
                  maxLines: 2,
                  required: true,
                  icon: Icons.home_work_rounded,
                ),
                buildField(
                  'City',
                  _city,
                  required: true,
                  icon: Icons.location_city_rounded,
                ),
                buildField(
                  'State / Province',
                  _state,
                  icon: Icons.map_rounded,
                ),
                buildField(
                  'Postal Code',
                  _postalCode,
                  keyboardType: TextInputType.number,
                  icon: Icons.markunread_mailbox_rounded,
                ),
              ],
            ),

            sectionHeader(
              'Tax Information',
              'Your business identification details',
              Icons.receipt_long_rounded,
            ),
            buildSectionCard(
              children: [
                buildField(
                  'Tax ID',
                  _taxId,
                  icon: Icons.badge_rounded,
                ),
              ],
            ),

            const SizedBox(height: 28),
            buildSaveButton(),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Keep your business information up to date',
                style: TextStyle(
                  color: mutedColor,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
