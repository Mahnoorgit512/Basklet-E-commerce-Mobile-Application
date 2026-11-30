
import 'package:flutter/material.dart';
import '../services/admin_service.dart';

class AdminPaymentsScreen extends StatefulWidget {
  const AdminPaymentsScreen({super.key});

  @override
  State<AdminPaymentsScreen> createState() =>
      _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState extends State<AdminPaymentsScreen> {
  static const Color primaryPurple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color pageBackground = Color(0xFFFBF9FE);
  static const Color borderColor = Color(0xFFE6D8F2);
  static const Color mutedText = Color(0xFF81758F);

  final TextEditingController searchController =
  TextEditingController();

  List<dynamic> payments = [];

  bool isLoading = true;
  String? errorMessage;

  String selectedPaymentStatus = 'all';
  int currentPage = 1;
  int totalPages = 1;
  int totalRecords = 0;

  @override
  void initState() {
    super.initState();
    loadPayments();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadPayments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await AdminService.getOrders(
        search: searchController.text,
        paymentStatus: selectedPaymentStatus,
        page: currentPage,
        pageSize: 10,
      );

      if (!mounted) return;

      setState(() {
        payments = List<dynamic>.from(response['items'] ?? []);
        totalRecords = response['total'] ?? 0;
        totalPages = response['total_pages'] ?? 1;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  String money(dynamic value) {
    final amount =
        double.tryParse(value?.toString() ?? '0') ?? 0;
    return 'Rs. ${amount.toStringAsFixed(2)}';
  }

  String dateText(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString()).toLocal();
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  Color paymentColor(String status) {
    return status.toLowerCase() == 'paid'
        ? const Color(0xFF21865A)
        : const Color(0xFFD58A26);
  }

  Widget paymentBadge(String status) {
    final color = paymentColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.18),
        ),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }

  Future<void> openPaymentDetails(
      Map<String, dynamic> payment,
      ) async {
    final id = int.tryParse(payment['id'].toString());
    if (id == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PaymentDetailsDialog(
          orderId: id,
          money: money,
          dateText: dateText,
          onUpdated: loadPayments,
        );
      },
    );
  }

  // ---------------------------------------------------------
  // MOBILE PAYMENT CARD
  // ---------------------------------------------------------

  Widget paymentCard(Map<String, dynamic> payment) {
    final status =
        payment['payment_status']?.toString() ?? 'Pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.045),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 450;

          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => openPaymentDetails(payment),
            child: Padding(
              padding: EdgeInsets.all(compact ? 13 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: lavender,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.receipt_long_outlined,
                          color: primaryPurple,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ORDER NUMBER',
                              style: TextStyle(
                                color: mutedText,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.7,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              payment['order_number']?.toString() ?? '-',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: darkPurple,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 7),
                      paymentBadge(status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCFAFE),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: borderColor.withOpacity(0.7),
                      ),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 19,
                          backgroundColor: lavender,
                          child: Icon(
                            Icons.person_outline,
                            color: primaryPurple,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                payment['customer_name']?.toString() ?? '-',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: darkPurple,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                payment['phone']?.toString() ?? '-',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: mutedText,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  if (compact)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _paymentInfo(
                          'Payment method',
                          payment['payment_type']?.toString() ?? '-',
                          Icons.account_balance_wallet_outlined,
                        ),
                        const SizedBox(height: 13),
                        _paymentInfo(
                          'Order amount',
                          money(payment['total']),
                          Icons.payments_outlined,
                          highlight: true,
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: _paymentInfo(
                            'Payment method',
                            payment['payment_type']?.toString() ?? '-',
                            Icons.account_balance_wallet_outlined,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _paymentInfo(
                            'Order amount',
                            money(payment['total']),
                            Icons.payments_outlined,
                            highlight: true,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 14),
                  const Divider(color: borderColor, height: 1),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 8,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 13,
                            color: mutedText,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            dateText(payment['created_at']),
                            style: const TextStyle(
                              color: mutedText,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View details',
                            style: TextStyle(
                              color: primaryPurple,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(width: 5),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 15,
                            color: primaryPurple,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _paymentInfo(
      String label,
      String value,
      IconData icon, {
        bool highlight = false,
      }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: primaryPurple, size: 17),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: TextStyle(
                  color: highlight ? primaryPurple : darkPurple,
                  fontWeight: FontWeight.w700,
                  fontSize: highlight ? 15 : 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------
  // DESKTOP PAYMENT TABLE
  // ---------------------------------------------------------

  Widget _desktopHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 14,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF6F0FC),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(13),
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            flex: 3,
            child: _TableHeading('ORDER'),
          ),
          Expanded(
            flex: 3,
            child: _TableHeading('CUSTOMER'),
          ),
          Expanded(
            flex: 2,
            child: _TableHeading('METHOD'),
          ),
          Expanded(
            flex: 2,
            child: _TableHeading('AMOUNT'),
          ),
          Expanded(
            flex: 2,
            child: _TableHeading('STATUS'),
          ),
          Expanded(
            flex: 2,
            child: _TableHeading('DATE'),
          ),
          SizedBox(
            width: 65,
            child: _TableHeading(''),
          ),
        ],
      ),
    );
  }

  Widget _desktopPaymentRow(Map<String, dynamic> payment) {
    final status =
        payment['payment_status']?.toString() ?? 'Pending';

    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: () => openPaymentDetails(payment),
        child: Container(
          constraints: const BoxConstraints(minHeight: 67),
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 10,
          ),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: borderColor),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  payment['order_number']?.toString() ?? '-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: darkPurple,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        payment['customer_name']?.toString() ?? '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: darkPurple,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        payment['phone']?.toString() ?? '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: mutedText,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  payment['payment_type']?.toString() ?? '-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 11,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  money(payment['total']),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: primaryPurple,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: paymentBadge(status),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  dateText(payment['created_at']),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 11,
                  ),
                ),
              ),
              SizedBox(
                width: 65,
                child: IconButton(
                  tooltip: 'View payment details',
                  onPressed: () => openPaymentDetails(payment),
                  icon: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 19,
                    color: primaryPurple,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopPayments() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _desktopHeader(),
          Expanded(
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: payments.length,
              itemBuilder: (context, index) {
                return _desktopPaymentRow(
                  Map<String, dynamic>.from(payments[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // PAGINATION
  // ---------------------------------------------------------

  Widget pagination() {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 5,
        horizontal: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: currentPage > 1
                ? () {
              setState(() {
                currentPage--;
              });
              loadPayments();
            }
                : null,
            icon: const Icon(Icons.chevron_left),
            color: primaryPurple,
          ),
          Flexible(
            child: Text(
              'Page $currentPage of $totalPages',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: darkPurple,
                fontSize: 13,
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: currentPage < totalPages
                ? () {
              setState(() {
                currentPage++;
              });
              loadPayments();
            }
                : null,
            icon: const Icon(Icons.chevron_right),
            color: primaryPurple,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // SEARCH AND FILTERS
  // ---------------------------------------------------------

  Widget _buildSearchField() {
    return TextField(
      controller: searchController,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) {
        currentPage = 1;
        loadPayments();
      },
      decoration: InputDecoration(
        hintText: 'Search order, customer or phone...',
        hintStyle: const TextStyle(
          color: mutedText,
          fontSize: 13,
        ),
        prefixIcon: const Icon(
          Icons.search,
          color: primaryPurple,
        ),
        suffixIcon: IconButton(
          onPressed: () {
            currentPage = 1;
            loadPayments();
          },
          icon: const Icon(
            Icons.arrow_forward_rounded,
            color: primaryPurple,
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: primaryPurple,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 430;

        final dropdown = DropdownButtonFormField<String>(
          value: selectedPaymentStatus,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Payment status',
            labelStyle: const TextStyle(color: mutedText),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: primaryPurple),
            ),
          ),
          items: ['all', 'Pending', 'Paid'].map((value) {
            return DropdownMenuItem(
              value: value,
              child: Text(
                value == 'all' ? 'All payments' : value,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value == null) return;

            setState(() {
              selectedPaymentStatus = value;
              currentPage = 1;
            });

            loadPayments();
          },
        );

        final clearButton = TextButton.icon(
          onPressed: () {
            searchController.clear();

            setState(() {
              selectedPaymentStatus = 'all';
              currentPage = 1;
            });

            loadPayments();
          },
          icon: const Icon(Icons.filter_alt_off, size: 18),
          label: const Text('Clear filters'),
          style: TextButton.styleFrom(
            foregroundColor: primaryPurple,
          ),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              dropdown,
              Align(
                alignment: Alignment.centerRight,
                child: clearButton,
              ),
            ],
          );
        }

        return Row(
          children: [
            SizedBox(width: 230, child: dropdown),
            const SizedBox(width: 10),
            clearButton,
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------
  // EMPTY AND ERROR STATES
  // ---------------------------------------------------------

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(
                color: lavender,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.payments_outlined,
                size: 42,
                color: primaryPurple,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No payment records found',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: darkPurple,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try changing your search or payment filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: mutedText,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 45,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load payments',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: mutedText,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: loadPayments,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // MAIN RESPONSIVE SCREEN
  // ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        elevation: 0,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                primaryPurple,
                darkPurple,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'Payment Management',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh payments',
            onPressed: loadPayments,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isDesktop = width >= 950;
            final horizontalPadding = width < 400 ? 12.0 : 20.0;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1450),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isDesktop ? 26 : horizontalPadding,
                    isDesktop ? 20 : 16,
                    isDesktop ? 26 : horizontalPadding,
                    12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Payments',
                                  style: TextStyle(
                                    fontSize: isDesktop ? 22 : 23,
                                    fontWeight: FontWeight.bold,
                                    color: darkPurple,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                const Text(
                                  'Review order payments and update payment records.',
                                  style: TextStyle(
                                    color: mutedText,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isDesktop)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                color: lavender,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderColor),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.receipt_long_outlined,
                                    size: 17,
                                    color: primaryPurple,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '$totalRecords records',
                                    style: const TextStyle(
                                      color: darkPurple,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: isDesktop ? 15 : 18),

                      // Desktop puts search and filters side by side.
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: _buildSearchField(),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              flex: 2,
                              child: _buildFilters(),
                            ),
                          ],
                        )
                      else ...[
                        _buildSearchField(),
                        const SizedBox(height: 12),
                        _buildFilters(),
                      ],

                      SizedBox(height: isDesktop ? 15 : 14),

                      if (!isDesktop)
                        Row(
                          children: [
                            const Icon(
                              Icons.receipt_long_outlined,
                              size: 17,
                              color: primaryPurple,
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                '$totalRecords payment records',
                                style: const TextStyle(
                                  color: darkPurple,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),

                      if (!isDesktop) const SizedBox(height: 10),

                      Expanded(
                        child: isLoading
                            ? const Center(
                          child: CircularProgressIndicator(
                            color: primaryPurple,
                          ),
                        )
                            : errorMessage != null
                            ? _buildErrorState()
                            : payments.isEmpty
                            ? _buildEmptyState()
                            : isDesktop
                            ? RefreshIndicator(
                          color: primaryPurple,
                          onRefresh: loadPayments,
                          child: _buildDesktopPayments(),
                        )
                            : RefreshIndicator(
                          color: primaryPurple,
                          onRefresh: loadPayments,
                          child: ListView.builder(
                            physics:
                            const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(
                              top: 2,
                              bottom: 10,
                            ),
                            itemCount: payments.length,
                            itemBuilder: (context, index) {
                              return paymentCard(
                                Map<String, dynamic>.from(
                                  payments[index],
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      if (!isLoading && payments.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        pagination(),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TableHeading extends StatelessWidget {
  final String text;

  const _TableHeading(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: Color(0xFF81758F),
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.6,
      ),
    );
  }
}

// =============================================================
// PAYMENT DETAILS DIALOG
// =============================================================

class PaymentDetailsDialog extends StatefulWidget {
  final int orderId;
  final String Function(dynamic) money;
  final String Function(dynamic) dateText;
  final Future<void> Function() onUpdated;

  const PaymentDetailsDialog({
    super.key,
    required this.orderId,
    required this.money,
    required this.dateText,
    required this.onUpdated,
  });

  @override
  State<PaymentDetailsDialog> createState() =>
      _PaymentDetailsDialogState();
}

class _PaymentDetailsDialogState
    extends State<PaymentDetailsDialog> {
  static const Color primaryPurple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color borderColor = Color(0xFFE6D8F2);
  static const Color mutedText = Color(0xFF81758F);

  Map<String, dynamic>? order;
  String? selectedStatus;
  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadDetails();
  }

  Future<void> loadDetails() async {
    try {
      final result =
      await AdminService.getOrderDetails(widget.orderId);

      if (!mounted) return;

      setState(() {
        order = result;
        selectedStatus = result['payment_status']?.toString();
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> updatePayment() async {
    if (selectedStatus == null ||
        selectedStatus == order?['payment_status']) {
      return;
    }

    setState(() => isSaving = true);

    try {
      final result = await AdminService.updatePaymentStatus(
        widget.orderId,
        selectedStatus!,
      );

      if (!mounted) return;

      setState(() {
        order = result;
        selectedStatus = result['payment_status']?.toString();
        isSaving = false;
      });

      await widget.onUpdated();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment status updated successfully'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment update failed: $e'),
        ),
      );
    }
  }

  Widget info(String label, dynamic value) {
    final displayValue =
    value?.toString().isNotEmpty == true
        ? value.toString()
        : '-';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 320) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayValue,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: darkPurple,
                    fontSize: 13,
                  ),
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(width: 125),
              Expanded(
                child: Text(
                  displayValue,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: darkPurple,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDialogContent() {
    final cancelled = order!['status'] == 'Cancelled';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: lavender,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                color: primaryPurple,
              ),
            ),
            const SizedBox(width: 11),
            const Expanded(
              child: Text(
                'Payment Details',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: darkPurple,
                ),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.close,
                color: mutedText,
              ),
            ),
          ],
        ),
        const Divider(color: borderColor),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                info('Order number', order!['order_number']),
                info('Customer', order!['full_name']),
                info('Phone', order!['phone']),
                info(
                  'Order date',
                  widget.dateText(order!['created_at']),
                ),
                info('Payment method', order!['payment_type']),
                info(
                  'Payment method ID',
                  order!['payment_method_id'],
                ),
                const SizedBox(height: 8),
                const Divider(color: borderColor),
                const SizedBox(height: 8),
                const Text(
                  'Order Summary',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: darkPurple,
                  ),
                ),
                const SizedBox(height: 8),
                info(
                  'Subtotal',
                  widget.money(order!['subtotal']),
                ),
                info(
                  'Delivery fee',
                  widget.money(order!['delivery_fee']),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 7, bottom: 12),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: lavender.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Total amount',
                          style: TextStyle(
                            color: darkPurple,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          widget.money(order!['total']),
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            color: primaryPurple,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                info('Order status', order!['status']),
                const SizedBox(height: 10),
                const Divider(color: borderColor),
                const SizedBox(height: 10),
                const Text(
                  'Payment Status',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: darkPurple,
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  isExpanded: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 13,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: const BorderSide(color: borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: const BorderSide(color: borderColor),
                    ),
                  ),
                  items: ['Pending', 'Paid'].map((value) {
                    return DropdownMenuItem(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: isSaving || cancelled
                      ? null
                      : (value) {
                    setState(() {
                      selectedStatus = value;
                    });
                  },
                ),
                if (cancelled)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 16,
                          color: Colors.red,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            'Cancelled orders cannot be marked as paid.',
                            style: TextStyle(
                              color: Colors.red.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isSaving || cancelled
                ? null
                : updatePayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryPurple,
              disabledBackgroundColor: Colors.grey.shade300,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            child: isSaving
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
                : const Text(
              'Update Payment Status',
              style: TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: screenWidth < 500 ? 12 : 28,
        vertical: 20,
      ),
      backgroundColor: Colors.transparent,
      child: Container(
        width: screenWidth < 600 ? double.infinity : 520,
        constraints: BoxConstraints(
          maxHeight: screenHeight * 0.88,
        ),
        padding: EdgeInsets.all(screenWidth < 400 ? 14 : 21),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: primaryPurple.withOpacity(0.12),
              blurRadius: 25,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: isLoading
            ? const Center(
          child: Padding(
            padding: EdgeInsets.all(30),
            child: CircularProgressIndicator(
              color: primaryPurple,
            ),
          ),
        )
            : errorMessage != null
            ? SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 40,
              ),
              const SizedBox(height: 12),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: mutedText),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: loadDetails,
                child: const Text('Try Again'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        )
            : order == null
            ? const Padding(
          padding: EdgeInsets.all(25),
          child: Text('Payment record not found'),
        )
            : _buildDialogContent(),
      ),
    );
  }
}
