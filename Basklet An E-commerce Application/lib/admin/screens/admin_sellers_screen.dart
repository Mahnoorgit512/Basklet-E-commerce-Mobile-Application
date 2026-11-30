
import 'package:flutter/material.dart';
import '../services/admin_service.dart';

class AdminSellersScreen extends StatefulWidget {
  AdminSellersScreen({super.key});

  @override
  State<AdminSellersScreen> createState() => _AdminSellersScreenState();
}

class _AdminSellersScreenState extends State<AdminSellersScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<dynamic> _applications = [];

  String _selectedStatus = 'All';

  bool _isLoading = true;
  bool _isProcessing = false;

  int _page = 1;
  int _totalPages = 1;
  int _total = 0;

  final List<String> _statuses = [
    'All',
    'Pending',
    'Approved',
    'Rejected',
    'Suspended',
  ];

  static const Color primaryPurple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color backgroundColor = Color(0xFFFBF9FE);
  static const Color borderColor = Color(0xFFE6D8F2);
  static const Color mutedColor = Color(0xFF81758F);

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadApplications() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await AdminService.getSellerApplications(
        search: _searchController.text,
        status: _selectedStatus,
        page: _page,
        pageSize: 10,
      );

      if (!mounted) return;

      setState(() {
        _applications = response['items'] ?? [];
        _total = response['total'] ?? 0;
        _totalPages = response['total_pages'] ?? 1;
        _page = response['page'] ?? _page;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage('Failed to load seller applications: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'suspended':
        return Colors.orange;
      case 'pending':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Widget _statusBadge(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.15),
        ),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 10,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Future<void> _openDetails(int applicationId) async {
    try {
      final data = await AdminService.getSellerApplicationDetails(
        applicationId,
      );

      if (!mounted) return;

      await showDialog(
        context: context,
        barrierDismissible: !_isProcessing,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              final screenWidth = MediaQuery.of(context).size.width;
              final screenHeight = MediaQuery.of(context).size.height;

              return Dialog(
                insetPadding: EdgeInsets.symmetric(
                  horizontal: screenWidth < 500 ? 12 : 28,
                  vertical: 20,
                ),
                backgroundColor: Colors.transparent,
                child: Container(
                  width: 700,
                  constraints: BoxConstraints(
                    maxWidth: 700,
                    maxHeight: screenHeight * 0.88,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: darkPurple.withOpacity(0.15),
                        blurRadius: 25,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Dialog header
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              darkPurple,
                              primaryPurple,
                            ],
                          ),
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Seller Application Details',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                Navigator.pop(dialogContext);
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Scrollable dialog content
                      Flexible(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(
                            screenWidth < 400 ? 16 : 24,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _statusBadge(
                                data['status']?.toString() ?? 'Unknown',
                              ),

                              const SizedBox(height: 20),

                              _detail('Application ID', data['id']),
                              _detail('Business Name', data['business_name']),
                              _detail('Owner Name', data['owner_name']),
                              _detail('Phone', data['phone']),
                              _detail('Business Email', data['business_email']),
                              _detail('Business Type', data['business_type']),
                              _detail(
                                'Business Description',
                                data['business_description'],
                              ),
                              _detail(
                                'Business Address',
                                data['business_address'],
                              ),
                              _detail('City', data['city']),
                              _detail('State', data['state']),
                              _detail('Postal Code', data['postal_code']),
                              _detail('Tax ID', data['tax_id']),
                              _detail(
                                'Identity Document',
                                data['identity_document_url'],
                              ),
                              _detail(
                                'Rejection Reason',
                                data['rejection_reason'],
                              ),
                              _detail('Submitted', data['created_at']),
                              _detail('Reviewed', data['reviewed_at']),

                              const SizedBox(height: 24),

                              _buildDecisionButtons(
                                data,
                                dialogContext,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    } catch (e) {
      _showMessage('Could not load application details: $e');
    }
  }

  Widget _detail(String label, dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;

        if (isNarrow) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: mutedColor,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  value.toString(),
                  style: const TextStyle(
                    fontSize: 13,
                    color: darkPurple,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(
                  color: borderColor,
                  height: 1,
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 155,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: mutedColor,
                  ),
                ),
              ),
              Expanded(
                child: SelectableText(
                  value.toString(),
                  style: const TextStyle(
                    fontSize: 13,
                    color: darkPurple,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDecisionButtons(
      Map<String, dynamic> data,
      BuildContext dialogContext,
      ) {
    final status = (data['status'] ?? '').toString().toLowerCase();

    if (status == 'pending') {
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          ElevatedButton.icon(
            onPressed: _isProcessing
                ? null
                : () => _confirmDecision(
              data,
              'approved',
              dialogContext,
            ),
            icon: const Icon(Icons.check_rounded),
            label: const Text('Approve Seller'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 13,
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: _isProcessing
                ? null
                : () => _confirmDecision(
              data,
              'rejected',
              dialogContext,
            ),
            icon: const Icon(Icons.close_rounded),
            label: const Text('Reject Application'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 13,
              ),
            ),
          ),
        ],
      );
    }

    if (status == 'approved') {
      return ElevatedButton.icon(
        onPressed: _isProcessing
            ? null
            : () => _confirmDecision(
          data,
          'suspended',
          dialogContext,
        ),
        icon: const Icon(Icons.block_rounded),
        label: const Text('Suspend Seller'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 13,
          ),
        ),
      );
    }

    if (status == 'suspended') {
      return ElevatedButton.icon(
        onPressed: _isProcessing
            ? null
            : () => _confirmDecision(
          data,
          'approved',
          dialogContext,
        ),
        icon: const Icon(Icons.check_circle_rounded),
        label: const Text('Reactivate Seller'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 13,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Future<void> _confirmDecision(
      Map<String, dynamic> data,
      String decision,
      BuildContext dialogContext,
      ) async {
    String rejectionReason = '';

    if (decision == 'rejected') {
      final controller = TextEditingController();

      final result = await showDialog<String>(
        context: context,
        builder: (context) {
          return AlertDialog(
            scrollable: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text('Reject Application'),
            content: TextField(
              controller: controller,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Rejection reason',
                hintText: 'Explain why this application is rejected',
                filled: true,
                fillColor: backgroundColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: primaryPurple,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (controller.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a rejection reason'),
                      ),
                    );
                    return;
                  }

                  Navigator.pop(context, controller.text.trim());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryPurple,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Continue'),
              ),
            ],
          );
        },
      );

      controller.dispose();

      if (result == null) return;

      rejectionReason = result;
    } else {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            scrollable: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text('Confirm Action'),
            content: Text(
              'Are you sure you want to ${decision == 'approved' ? 'approve/reactivate' : 'suspend'} this seller?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryPurple,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Confirm'),
              ),
            ],
          );
        },
      );

      if (confirmed != true) return;
    }

    if (!mounted) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      await AdminService.decideSellerApplication(
        applicationId: data['id'],
        status: decision,
        rejectionReason: rejectionReason.isEmpty
            ? null
            : rejectionReason,
      );

      if (!mounted) return;

      Navigator.pop(dialogContext);

      _showMessage('Seller application updated successfully');

      await _loadApplications();
    } catch (e) {
      _showMessage('Action failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Widget _applicationCard(Map<String, dynamic> application) {
    final status = application['status']?.toString() ?? 'Unknown';

    final businessName =
        application['business_name'] ?? 'Unnamed Business';
    final ownerName = application['owner_name'] ?? 'Unknown Owner';
    final email = application['business_email'] ?? '';
    final city = application['city'] ?? '';

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: borderColor),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          _openDetails(application['id']);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 420;

              final businessInfo = Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      businessName.toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: darkPurple,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      ownerName.toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: mutedColor,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              );

              final iconBox = Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFF0E5FF),
                      Color(0xFFE4D1F8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: primaryPurple,
                  size: 25,
                ),
              );

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        iconBox,
                        const SizedBox(width: 12),
                        businessInfo,
                      ],
                    ),
                    const SizedBox(height: 13),

                    Padding(
                      padding: const EdgeInsets.only(left: 60),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (email.toString().isNotEmpty)
                            _cardInfoRow(
                              Icons.email_outlined,
                              email.toString(),
                            ),
                          if (city.toString().isNotEmpty)
                            _cardInfoRow(
                              Icons.location_on_outlined,
                              city.toString(),
                            ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _statusBadge(status),
                              const Spacer(),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 19,
                                color: mutedColor,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  iconBox,
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          businessName.toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: darkPurple,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          ownerName.toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: mutedColor,
                            fontSize: 12,
                          ),
                        ),
                        if (email.toString().isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text(
                            email.toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: mutedColor,
                            ),
                          ),
                        ],
                        if (city.toString().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          _cardInfoRow(
                            Icons.location_on_outlined,
                            city.toString(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _statusBadge(status),
                  const SizedBox(width: 10),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: mutedColor,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _cardInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 13,
            color: mutedColor,
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: mutedColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _page > 1
                    ? () {
                  setState(() {
                    _page--;
                  });
                  _loadApplications();
                }
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
                color: primaryPurple,
              ),
              Flexible(
                child: Text(
                  'Page $_page of $_totalPages',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: darkPurple,
                    fontSize: 13,
                  ),
                ),
              ),
              IconButton(
                onPressed: _page < _totalPages
                    ? () {
                  setState(() {
                    _page++;
                  });
                  _loadApplications();
                }
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
                color: primaryPurple,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onSubmitted: (value) {
        _page = 1;
        _loadApplications();
      },
      decoration: InputDecoration(
        hintText: 'Search business, owner, email...',
        hintStyle: const TextStyle(
          fontSize: 12,
          color: mutedColor,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: primaryPurple,
        ),
        suffixIcon: IconButton(
          onPressed: () {
            _searchController.clear();
            _page = 1;
            _loadApplications();
          },
          icon: const Icon(
            Icons.close_rounded,
            color: mutedColor,
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: primaryPurple,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedStatus,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Filter by status',
        labelStyle: const TextStyle(
          color: mutedColor,
          fontSize: 12,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: primaryPurple,
            width: 1.5,
          ),
        ),
      ),
      items: _statuses.map((status) {
        return DropdownMenuItem(
          value: status,
          child: Text(
            status,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          _selectedStatus = value;
          _page = 1;
        });

        _loadApplications();
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: const BoxDecoration(
                color: lavender,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.store_outlined,
                size: 42,
                color: primaryPurple,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No Seller Applications Found',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: darkPurple,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Try changing your search or status filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: mutedColor,
                fontSize: 13,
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
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Seller Management',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 19,
          ),
        ),
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadApplications,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 700;

            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: constraints.maxWidth < 400 ? 14 : 22,
                vertical: 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Page heading
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Seller Applications',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: darkPurple,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Review and manage marketplace sellers',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: lavender,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$_total',
                          style: const TextStyle(
                            color: darkPurple,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Responsive search and filter
                  if (isWide)
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: _buildSearchField(),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          flex: 1,
                          child: _buildStatusDropdown(),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildSearchField(),
                        const SizedBox(height: 12),
                        _buildStatusDropdown(),
                      ],
                    ),

                  const SizedBox(height: 18),

                  // Applications list
                  Expanded(
                    child: _isLoading
                        ? const Center(
                      child: CircularProgressIndicator(
                        color: primaryPurple,
                      ),
                    )
                        : _applications.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                      color: primaryPurple,
                      onRefresh: _loadApplications,
                      child: ListView.builder(
                        physics:
                        const AlwaysScrollableScrollPhysics(),
                        itemCount: _applications.length,
                        itemBuilder: (context, index) {
                          return _applicationCard(
                            Map<String, dynamic>.from(
                              _applications[index],
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  if (!_isLoading && _applications.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildPagination(),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
