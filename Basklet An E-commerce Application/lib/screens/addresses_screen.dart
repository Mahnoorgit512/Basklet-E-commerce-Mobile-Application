
import 'package:flutter/material.dart';
import '../services/address_service.dart';

class AddressesScreen extends StatefulWidget {
  AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  final Color purple = const Color(0xFF7C3DB5);

  List<Map<String, dynamic>> addresses = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadAddresses();
  }

  Future<void> loadAddresses() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      addresses = await AddressService.getAddresses();
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: purple,
      ),
    );
  }

  Future<void> openAddressForm({Map<String, dynamic>? existing}) async {
    final fullNameController = TextEditingController(
      text: existing?['full_name'] ?? '',
    );
    final phoneController = TextEditingController(
      text: existing?['phone'] ?? '',
    );
    final addressController = TextEditingController(
      text: existing?['address_line'] ?? '',
    );
    final cityController = TextEditingController(
      text: existing?['city'] ?? '',
    );
    final stateController = TextEditingController(
      text: existing?['state'] ?? '',
    );
    final postalController = TextEditingController(
      text: existing?['postal_code'] ?? '',
    );

    String addressType = existing?['address_type'] ?? 'Home';
    bool isDefault = existing?['is_default'] == true;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFFBF9FE),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                existing == null ? 'Add Address' : 'Edit Address',
                style: const TextStyle(
                  color: Color(0xFF54218B),
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    buildField(
                      'Full Name',
                      fullNameController,
                      Icons.person_outline,
                    ),
                    buildField(
                      'Phone Number',
                      phoneController,
                      Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    buildField(
                      'Complete Address',
                      addressController,
                      Icons.location_on_outlined,
                      maxLines: 2,
                    ),
                    buildField(
                      'City',
                      cityController,
                      Icons.location_city_outlined,
                    ),
                    buildField(
                      'State (Optional)',
                      stateController,
                      Icons.map_outlined,
                    ),
                    buildField(
                      'Postal Code (Optional)',
                      postalController,
                      Icons.markunread_mailbox_outlined,
                    ),
                    DropdownButtonFormField<String>(
                      value: addressType,
                      decoration: InputDecoration(
                        labelText: 'Address Type',
                        labelStyle: const TextStyle(
                          color: Color(0xFF81758F),
                        ),
                        prefixIcon: Icon(
                          Icons.home_work_outlined,
                          color: purple,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(
                            color: Color(0xFFDCC5F2),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: BorderSide(
                            color: purple,
                            width: 1.5,
                          ),
                        ),
                      ),
                      items: ['Home', 'Work', 'Other'].map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            addressType = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: isDefault,
                      activeColor: purple,
                      title: const Text(
                        'Set as default address',
                        style: TextStyle(
                          color: Color(0xFF54218B),
                          fontSize: 14,
                        ),
                      ),
                      onChanged: (value) {
                        setDialogState(() {
                          isDefault = value ?? false;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Color(0xFF81758F),
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  onPressed: () async {
                    if (fullNameController.text.trim().length < 2 ||
                        phoneController.text.trim().length < 7 ||
                        addressController.text.trim().length < 5 ||
                        cityController.text.trim().length < 2) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please complete the required fields',
                          ),
                        ),
                      );
                      return;
                    }

                    try {
                      if (existing == null) {
                        await AddressService.addAddress(
                          fullName: fullNameController.text.trim(),
                          phone: phoneController.text.trim(),
                          addressLine: addressController.text.trim(),
                          city: cityController.text.trim(),
                          state: stateController.text.trim().isEmpty
                              ? null
                              : stateController.text.trim(),
                          postalCode: postalController.text.trim().isEmpty
                              ? null
                              : postalController.text.trim(),
                          addressType: addressType,
                          isDefault: isDefault || addresses.isEmpty,
                        );
                      } else {
                        await AddressService.updateAddress(
                          existing['id'],
                          fullName: fullNameController.text.trim(),
                          phone: phoneController.text.trim(),
                          addressLine: addressController.text.trim(),
                          city: cityController.text.trim(),
                          state: stateController.text.trim().isEmpty
                              ? null
                              : stateController.text.trim(),
                          postalCode: postalController.text.trim().isEmpty
                              ? null
                              : postalController.text.trim(),
                          addressType: addressType,
                          isDefault: isDefault,
                        );
                      }

                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext, true);
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            e.toString().replaceFirst('Exception: ', ''),
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Save Address'),
                ),
              ],
            );
          },
        );
      },
    );

    fullNameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    cityController.dispose();
    stateController.dispose();
    postalController.dispose();

    if (result == true) {
      await loadAddresses();
      showMessage(
        existing == null
            ? 'Address added successfully'
            : 'Address updated successfully',
      );
    }
  }

  Widget buildField(
      String label,
      TextEditingController controller,
      IconData icon, {
        TextInputType keyboardType = TextInputType.text,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: Color(0xFF81758F),
          ),
          prefixIcon: Icon(icon, color: purple),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: Color(0xFFDCC5F2),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(
              color: purple,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> setDefaultAddress(int id) async {
    try {
      await AddressService.setDefault(id);
      await loadAddresses();
      showMessage('Default address updated');
    } catch (e) {
      showMessage(e.toString());
    }
  }

  Future<void> deleteAddress(Map<String, dynamic> address) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFBF9FE),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Delete Address',
            style: TextStyle(
              color: Color(0xFF54218B),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to delete this address?',
            style: TextStyle(
              color: Color(0xFF81758F),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Color(0xFF81758F),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await AddressService.deleteAddress(address['id']);
      await loadAddresses();
      showMessage('Address deleted successfully');
    } catch (e) {
      showMessage(e.toString());
    }
  }

  Widget addressCard(Map<String, dynamic> address) {
    final isDefault = address['is_default'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDefault
              ? purple
              : const Color(0xFFDCC5F2),
          width: isDefault ? 1.6 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.08),
            blurRadius: 13,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 39,
                width: 39,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0E5FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.location_on_outlined,
                  color: purple,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  address['address_type'] ?? 'Address',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF54218B),
                  ),
                ),
              ),
              if (isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0E5FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'DEFAULT',
                    style: TextStyle(
                      color: Color(0xFF7C3DB5),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            address['full_name'] ?? '',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: Color(0xFF54218B),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.phone_outlined,
                size: 16,
                color: Color(0xFF9A8DA7),
              ),
              const SizedBox(width: 7),
              Text(
                address['phone'] ?? '',
                style: const TextStyle(
                  color: Color(0xFF81758F),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.map_outlined,
                size: 17,
                color: Color(0xFF9A8DA7),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  [
                    address['address_line'],
                    address['city'],
                    address['state'],
                    address['postal_code'],
                  ].where((value) =>
                  value != null && value.toString().isNotEmpty)
                      .join(', '),
                  style: const TextStyle(
                    color: Color(0xFF81758F),
                    height: 1.5,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFFEDE4F5)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 5,
            runSpacing: 2,
            children: [
              TextButton.icon(
                onPressed: () => openAddressForm(existing: address),
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('Edit'),
                style: TextButton.styleFrom(
                  foregroundColor: purple,
                ),
              ),
              TextButton.icon(
                onPressed: () => deleteAddress(address),
                icon: const Icon(Icons.delete_outline, size: 17),
                label: const Text('Delete'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red,
                ),
              ),
              if (!isDefault)
                TextButton(
                  onPressed: () => setDefaultAddress(address['id']),
                  style: TextButton.styleFrom(
                    foregroundColor: purple,
                  ),
                  child: const Text('Set Default'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF9FE),
      appBar: AppBar(
        title: const Text(
          'My Addresses',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF54218B),
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF54218B),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xFFEDE4F5),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: isLoading
              ? Center(
            child: CircularProgressIndicator(color: purple),
          )
              : error != null
              ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 55,
                    color: Color(0xFFB9A0D5),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF81758F),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: loadAddresses,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
              : ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Saved Addresses',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF54218B),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0E5FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${addresses.length} saved',
                      style: const TextStyle(
                        color: Color(0xFF7C3DB5),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ...addresses.map(addressCard),
              if (addresses.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 50),
                  child: Column(
                    children: [
                      Container(
                        height: 95,
                        width: 95,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0E5FF),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Icon(
                          Icons.location_off_outlined,
                          size: 48,
                          color: Color(0xFF9B70C8),
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'No saved addresses yet',
                        style: TextStyle(
                          color: Color(0xFF54218B),
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              SizedBox(
                height: 53,
                child: ElevatedButton.icon(
                  onPressed: () => openAddressForm(),
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Add New Address',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: purple.withOpacity(0.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
