
import 'package:flutter/material.dart';
import '../services/admin_service.dart';

class AdminCustomersScreen extends StatefulWidget {
  AdminCustomersScreen({super.key});

  @override
  State<AdminCustomersScreen> createState() =>
      _AdminCustomersScreenState();
}

class _AdminCustomersScreenState extends State<AdminCustomersScreen> {
  static const Color purple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color background = Color(0xFFFBF9FE);
  static const Color borderColor = Color(0xFFE6D8F2);
  static const Color mutedText = Color(0xFF81758F);

  final TextEditingController searchController =
  TextEditingController();

  List<dynamic> customers = [];

  bool isLoading = true;
  String? errorMessage;

  String filter = 'all';
  int currentPage = 1;
  int totalPages = 1;
  int totalCustomers = 0;

  @override
  void initState() {
    super.initState();
    loadCustomers();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadCustomers() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await AdminService.getCustomers(
        search: searchController.text,
        filter: filter,
        page: currentPage,
      );

      if (!mounted) return;

      setState(() {
        customers = result['items'] ?? [];
        totalCustomers = result['total'] ?? 0;
        totalPages = result['total_pages'] ?? 1;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  Future<void> changeStatus(
      Map<String, dynamic> customer,
      ) async {
    final bool currentStatus = customer['is_active'] == true;
    final bool newStatus = !currentStatus;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: Text(
          newStatus ? 'Activate Customer' : 'Deactivate Customer',
          style: const TextStyle(
            color: darkPurple,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          newStatus
              ? 'Are you sure you want to activate this customer?'
              : 'Are you sure you want to deactivate this customer? '
              'They will no longer be able to access protected account features.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: mutedText),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: purple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await AdminService.updateCustomerStatus(
        customer['id'],
        newStatus,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus
                ? 'Customer activated successfully.'
                : 'Customer deactivated successfully.',
          ),
        ),
      );

      await loadCustomers();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  Future<void> showCustomerDetails(
      int customerId,
      ) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(
          color: purple,
        ),
      ),
    );

    try {
      final customer =
      await AdminService.getCustomerDetails(customerId);

      if (!mounted) return;

      Navigator.pop(context);

      await showDialog(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: Colors.white,
          elevation: 12,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 18,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 700,
              maxHeight: MediaQuery.of(context).size.height * 0.92,
            ),
            child: CustomerDetailsDialog(
              customer: customer,
              onStatusChanged: () async {
                await loadCustomers();
              },
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  Widget statusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: color.withOpacity(0.16),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget infoItem(
      String title,
      String value,
      IconData icon,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7FD),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFEDE4F5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: purple,
          ),
          const SizedBox(width: 7),
          Text(
            '$title: ',
            style: const TextStyle(
              fontSize: 11,
              color: mutedText,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              color: darkPurple,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget customerCard(Map<String, dynamic> customer) {
    final bool active = customer['is_active'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.055),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 390;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFF0E5FF),
                            Color(0xFFE5D1FA),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: darkPurple,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer['email']?.toString() ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: darkPurple,
                              fontSize: 13,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Customer ID: ${customer['id']}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    statusBadge(
                      active ? 'Active' : 'Inactive',
                      active ? Colors.green : Colors.red,
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 15),
                  child: Divider(
                    height: 1,
                    color: Color(0xFFEFE7F5),
                  ),
                ),
                Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: [
                    infoItem(
                      'Orders',
                      '${customer['total_orders'] ?? 0}',
                      Icons.shopping_bag_outlined,
                    ),
                    infoItem(
                      'Total spent',
                      'Rs. ${customer['total_spent'] ?? 0}',
                      Icons.payments_outlined,
                    ),
                    infoItem(
                      'Verified',
                      customer['is_verified'] == true ? 'Yes' : 'No',
                      Icons.verified_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (compact)
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => showCustomerDetails(
                            customer['id'],
                          ),
                          icon: const Icon(
                            Icons.visibility_outlined,
                            size: 18,
                          ),
                          label: const Text('View Details'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: purple,
                            side: const BorderSide(
                              color: borderColor,
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 9),
                      SizedBox(
                        width: double.infinity,
                        child: _buildStatusButton(customer, active),
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => showCustomerDetails(
                            customer['id'],
                          ),
                          icon: const Icon(
                            Icons.visibility_outlined,
                            size: 18,
                          ),
                          label: const Text('View Details'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: purple,
                            side: const BorderSide(
                              color: borderColor,
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildStatusButton(customer, active),
                      ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatusButton(
      Map<String, dynamic> customer,
      bool active,
      ) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: active
            ? const Color(0xFFFFEEEE)
            : const Color(0xFFE7F7ED),
        foregroundColor: active
            ? Colors.red.shade700
            : Colors.green.shade700,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
          side: BorderSide(
            color: active
                ? Colors.red.withOpacity(0.15)
                : Colors.green.withOpacity(0.15),
          ),
        ),
      ),
      onPressed: () => changeStatus(customer),
      icon: Icon(
        active ? Icons.block_rounded : Icons.check_circle_outline,
        size: 18,
      ),
      label: Text(
        active ? 'Deactivate' : 'Activate',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget buildSearchField() {
    return TextField(
      controller: searchController,
      onSubmitted: (_) {
        currentPage = 1;
        loadCustomers();
      },
      decoration: InputDecoration(
        hintText: 'Search customers by email...',
        hintStyle: const TextStyle(
          color: Color(0xFFA69AAF),
          fontSize: 13,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: purple,
        ),
        suffixIcon: IconButton(
          onPressed: () {
            searchController.clear();
            currentPage = 1;
            loadCustomers();
          },
          icon: const Icon(
            Icons.clear_rounded,
            color: mutedText,
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 15,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: purple,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget buildFilterDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: borderColor),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: filter,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: purple,
          ),
          style: const TextStyle(
            color: darkPurple,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          items: const [
            DropdownMenuItem(
              value: 'all',
              child: Text('All customers'),
            ),
            DropdownMenuItem(
              value: 'active',
              child: Text('Active customers'),
            ),
            DropdownMenuItem(
              value: 'inactive',
              child: Text('Inactive customers'),
            ),
          ],
          onChanged: (value) {
            if (value == null) return;

            setState(() {
              filter = value;
              currentPage = 1;
            });

            loadCustomers();
          },
        ),
      ),
    );
  }

  Widget buildPagination() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          IconButton(
            onPressed: currentPage > 1
                ? () {
              currentPage--;
              loadCustomers();
            }
                : null,
            style: IconButton.styleFrom(
              backgroundColor: lavender,
              foregroundColor: purple,
            ),
            icon: const Icon(Icons.chevron_left),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 17,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: lavender,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Page $currentPage of $totalPages',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: darkPurple,
              ),
            ),
          ),
          IconButton(
            onPressed: currentPage < totalPages
                ? () {
              currentPage++;
              loadCustomers();
            }
                : null,
            style: IconButton.styleFrom(
              backgroundColor: lavender,
              foregroundColor: purple,
            ),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget buildContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: purple),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.redAccent,
                size: 45,
              ),
              const SizedBox(height: 12),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              ElevatedButton.icon(
                onPressed: loadCustomers,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (customers.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: lavender,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.people_outline_rounded,
                size: 40,
                color: purple,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'No customers found.',
              style: TextStyle(
                color: darkPurple,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Try changing your search or filter.',
              style: TextStyle(
                color: mutedText,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding =
        constraints.maxWidth < 600 ? 14.0 : 22.0;

        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            8,
            horizontalPadding,
            16,
          ),
          children: [
            ...customers.map(
                  (item) => customerCard(
                Map<String, dynamic>.from(item),
              ),
            ),
            buildPagination(),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth < 600 ? 14.0 : 24.0;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: purple,
        foregroundColor: Colors.white,
        title: const Text(
          'Customer Management',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadCustomers,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1150),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  20,
                  horizontalPadding,
                  10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Customers',
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                  color: darkPurple,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$totalCustomers registered customers',
                                style: const TextStyle(
                                  color: mutedText,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: lavender,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.people_alt_outlined,
                                color: purple,
                                size: 17,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '$totalCustomers',
                                style: const TextStyle(
                                  color: darkPurple,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < 480) {
                          return Column(
                            children: [
                              buildSearchField(),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: buildFilterDropdown(),
                              ),
                            ],
                          );
                        }

                        return Row(
                          children: [
                            Expanded(child: buildSearchField()),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 205,
                              child: buildFilterDropdown(),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: purple,
                  onRefresh: loadCustomers,
                  child: buildContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CustomerDetailsDialog extends StatefulWidget {
  final Map<String, dynamic> customer;
  final Future<void> Function() onStatusChanged;

  CustomerDetailsDialog({
    super.key,
    required this.customer,
    required this.onStatusChanged,
  });

  @override
  State<CustomerDetailsDialog> createState() =>
      _CustomerDetailsDialogState();
}

class _CustomerDetailsDialogState
    extends State<CustomerDetailsDialog> {
  static const Color purple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color borderColor = Color(0xFFE6D8F2);
  static const Color mutedText = Color(0xFF81758F);

  bool isUpdating = false;

  String dateText(dynamic value) {
    if (value == null) return 'Not available';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return value.toString();

    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> toggleStatus() async {
    if (isUpdating) return;

    setState(() {
      isUpdating = true;
    });

    try {
      final current = widget.customer['is_active'] == true;

      await AdminService.updateCustomerStatus(
        widget.customer['id'],
        !current,
      );

      if (!mounted) return;

      setState(() {
        widget.customer['is_active'] = !current;
      });

      await widget.onStatusChanged();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            current
                ? 'Customer deactivated.'
                : 'Customer activated.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isUpdating = false;
        });
      }
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 19, bottom: 11),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 19,
            decoration: BoxDecoration(
              color: purple,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: darkPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget detailLine(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 340) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: mutedText,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: constraints.maxWidth < 450 ? 115 : 145,
                child: Text(
                  title,
                  style: const TextStyle(
                    color: mutedText,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget buildOrderCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7FD),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                size: 18,
                color: purple,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item['order_number']?.toString() ?? '',
                  style: const TextStyle(
                    color: darkPurple,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                'Rs. ${item['total']}',
                style: const TextStyle(
                  color: darkPurple,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          detailLine('Name', item['full_name']?.toString() ?? ''),
          detailLine('Phone', item['phone']?.toString() ?? ''),
          detailLine('City', item['city']?.toString() ?? ''),
          detailLine('Order status', item['status']?.toString() ?? ''),
          detailLine(
            'Payment',
            item['payment_status']?.toString() ?? '',
          ),
          detailLine(
            'Date',
            dateText(item['created_at']),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customer = widget.customer;
    final orders = customer['orders'] as List? ?? [];
    final active = customer['is_active'] == true;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 15, 10, 13),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: lavender,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: purple,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Text(
                  'Customer Details',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: darkPurple,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
                color: mutedText,
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: borderColor),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 5, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionTitle('Account Information'),
                detailLine(
                  'Customer ID',
                  '${customer['id']}',
                ),
                detailLine(
                  'Email',
                  customer['email']?.toString() ?? '',
                ),
                detailLine(
                  'Account status',
                  active ? 'Active' : 'Inactive',
                ),
                detailLine(
                  'Email verified',
                  customer['is_verified'] == true ? 'Yes' : 'No',
                ),
                detailLine(
                  'Registered',
                  dateText(customer['created_at']),
                ),
                sectionTitle('Customer Statistics'),
                detailLine(
                  'Total orders',
                  '${customer['total_orders'] ?? 0}',
                ),
                detailLine(
                  'Total spent',
                  'Rs. ${customer['total_spent'] ?? 0}',
                ),
                sectionTitle('Order History'),
                if (orders.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF7FD),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: borderColor),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 30,
                          color: purple,
                        ),
                        SizedBox(height: 9),
                        Text(
                          'This customer has no orders yet.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: mutedText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...orders.map((order) {
                    final item = Map<String, dynamic>.from(order);
                    return buildOrderCard(item);
                  }),
              ],
            ),
          ),
        ),
        const Divider(height: 1, color: borderColor),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isUpdating ? null : toggleStatus,
              style: ElevatedButton.styleFrom(
                backgroundColor: active
                    ? const Color(0xFFFFEEEE)
                    : const Color(0xFFE7F7ED),
                foregroundColor: active
                    ? Colors.red.shade700
                    : Colors.green.shade700,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: active
                        ? Colors.red.withOpacity(0.15)
                        : Colors.green.withOpacity(0.15),
                  ),
                ),
              ),
              child: isUpdating
                  ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: active
                      ? Colors.red.shade700
                      : Colors.green.shade700,
                  strokeWidth: 2,
                ),
              )
                  : Text(
                active
                    ? 'Deactivate Customer'
                    : 'Activate Customer',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
