
import 'package:flutter/material.dart';
import '../services/seller_service.dart';

class SellerApplicationScreen extends StatefulWidget {
  const SellerApplicationScreen({super.key});

  @override
  State<SellerApplicationScreen> createState() =>
      _SellerApplicationScreenState();
}

class _SellerApplicationScreenState extends State<SellerApplicationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _businessName = TextEditingController();
  final _ownerName = TextEditingController();
  final _phone = TextEditingController();
  final _businessEmail = TextEditingController();
  final _businessType = TextEditingController();
  final _businessDescription = TextEditingController();
  final _businessAddress = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _postalCode = TextEditingController();
  final _taxId = TextEditingController();
  final _identityDocumentUrl = TextEditingController();

  bool _isSubmitting = false;

  final Color purple = const Color(0xFF7C3DB5);
  final Color darkPurple = const Color(0xFF54218B);
  final Color lavender = const Color(0xFFF0E5FF);
  final Color background = const Color(0xFFFBF9FE);
  final Color borderColor = const Color(0xFFE6D8F2);
  final Color muted = const Color(0xFF81758F);

  @override
  void dispose() {
    _businessName.dispose();
    _ownerName.dispose();
    _phone.dispose();
    _businessEmail.dispose();
    _businessType.dispose();
    _businessDescription.dispose();
    _businessAddress.dispose();
    _city.dispose();
    _state.dispose();
    _postalCode.dispose();
    _taxId.dispose();
    _identityDocumentUrl.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, int minLength) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    if (value.trim().length < minLength) {
      return 'Enter at least $minLength characters';
    }
    return null;
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required int minLength,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool required = true,
    String? Function(String?)? validator,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: required
            ? (validator ?? (value) => _validateRequired(value, minLength))
            : validator,
        style: const TextStyle(
          color: Color(0xFF342442),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: muted,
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

  Widget _sectionHeader(
      String title,
      String subtitle,
      IconData icon,
      ) {
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 15),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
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
                    color: muted,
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

  Widget _sectionCard(List<Widget> children) {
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
      child: Column(children: children),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            purple,
            const Color(0xFF9560C9),
            const Color(0xFFB58AE0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.19),
            blurRadius: 17,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            top: -28,
            child: Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.09),
              ),
            ),
          ),
          Positioned(
            right: 45,
            bottom: -45,
            child: Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.07),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 58,
                width: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.19),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.25),
                  ),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: Colors.white,
                  size: 31,
                ),
              ),
              const SizedBox(height: 19),
              const Text(
                'Become a BASKLET Seller',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                'Register your business and start your journey with our marketplace.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.88),
                  fontSize: 12,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.17),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: Colors.white,
                      size: 15,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'SELLER REGISTRATION',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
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
        onPressed: _isSubmitting ? null : _submitApplication,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          disabledBackgroundColor: purple.withOpacity(0.6),
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isSubmitting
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
              Icons.send_rounded,
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: 10),
            Text(
              'Submit Application',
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

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await SellerService.submitApplication(
        businessName: _businessName.text.trim(),
        ownerName: _ownerName.text.trim(),
        phone: _phone.text.trim(),
        businessEmail: _businessEmail.text.trim(),
        businessType: _businessType.text.trim(),
        businessDescription: _businessDescription.text.trim(),
        businessAddress: _businessAddress.text.trim(),
        city: _city.text.trim(),
        state: _state.text.trim().isEmpty ? null : _state.text.trim(),
        postalCode:
        _postalCode.text.trim().isEmpty ? null : _postalCode.text.trim(),
        taxId: _taxId.text.trim().isEmpty ? null : _taxId.text.trim(),
        identityDocumentUrl: _identityDocumentUrl.text.trim().isEmpty
            ? null
            : _identityDocumentUrl.text.trim(),
      );

      if (!mounted) return;

      Navigator.pushReplacementNamed(
        context,
        '/seller/application-status',
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Application submission failed: $error'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Seller Application',
          style: TextStyle(
            color: Color(0xFF342442),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: background,
        foregroundColor: darkPurple,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
          children: [
            _buildHeaderBanner(),

            _sectionHeader(
              'Business Information',
              'Tell us about your business',
              Icons.store_mall_directory_rounded,
            ),
            _sectionCard([
              _buildField(
                label: 'Business Name *',
                controller: _businessName,
                minLength: 2,
                icon: Icons.store_rounded,
              ),
              _buildField(
                label: 'Business Type *',
                controller: _businessType,
                minLength: 2,
                icon: Icons.category_rounded,
              ),
              _buildField(
                label: 'Business Description *',
                controller: _businessDescription,
                minLength: 10,
                maxLines: 4,
                icon: Icons.description_rounded,
              ),
            ]),

            _sectionHeader(
              'Owner & Contact Details',
              'How can we contact you?',
              Icons.person_outline_rounded,
            ),
            _sectionCard([
              _buildField(
                label: 'Owner Name *',
                controller: _ownerName,
                minLength: 2,
                icon: Icons.person_rounded,
              ),
              _buildField(
                label: 'Phone Number *',
                controller: _phone,
                minLength: 7,
                keyboardType: TextInputType.phone,
                icon: Icons.phone_rounded,
              ),
              _buildField(
                label: 'Business Email *',
                controller: _businessEmail,
                minLength: 5,
                keyboardType: TextInputType.emailAddress,
                icon: Icons.email_rounded,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Business email is required';
                  }
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                      .hasMatch(value.trim())) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
            ]),

            _sectionHeader(
              'Business Address',
              'Where is your business located?',
              Icons.location_on_outlined,
            ),
            _sectionCard([
              _buildField(
                label: 'Business Address *',
                controller: _businessAddress,
                minLength: 5,
                maxLines: 2,
                icon: Icons.home_work_rounded,
              ),
              _buildField(
                label: 'City *',
                controller: _city,
                minLength: 2,
                icon: Icons.location_city_rounded,
              ),
            ]),

            _sectionHeader(
              'Additional Information',
              'These details are optional',
              Icons.assignment_outlined,
            ),
            _sectionCard([
              _buildField(
                label: 'State / Province',
                controller: _state,
                minLength: 0,
                required: false,
                icon: Icons.map_rounded,
              ),
              _buildField(
                label: 'Postal Code',
                controller: _postalCode,
                minLength: 0,
                required: false,
                icon: Icons.markunread_mailbox_rounded,
              ),
              _buildField(
                label: 'Tax ID',
                controller: _taxId,
                minLength: 0,
                required: false,
                icon: Icons.badge_rounded,
              ),
              _buildField(
                label: 'Identity Document URL',
                controller: _identityDocumentUrl,
                minLength: 0,
                required: false,
                keyboardType: TextInputType.url,
                icon: Icons.link_rounded,
              ),
            ]),

            const SizedBox(height: 27),
            _buildSubmitButton(),
            const SizedBox(height: 15),
            Center(
              child: Text(
                'Please review your information before submitting.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: muted,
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
