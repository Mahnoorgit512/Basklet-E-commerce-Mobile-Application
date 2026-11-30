
import 'package:flutter/material.dart';
import '../services/seller_service.dart';

class SellerApplicationStatusScreen extends StatefulWidget {
  const SellerApplicationStatusScreen({super.key});

  @override
  State<SellerApplicationStatusScreen> createState() =>
      _SellerApplicationStatusScreenState();
}

class _SellerApplicationStatusScreenState
    extends State<SellerApplicationStatusScreen> {
  Map<String, dynamic>? _application;
  bool _isLoading = true;
  String? _error;

  final Color purple = const Color(0xFF7C3DB5);
  final Color darkPurple = const Color(0xFF54218B);
  final Color lavender = const Color(0xFFF0E5FF);
  final Color background = const Color(0xFFFBF9FE);
  final Color muted = const Color(0xFF81758F);

  @override
  void initState() {
    super.initState();
    _loadApplication();
  }

  Future<void> _loadApplication() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await SellerService.getMyApplication();

      if (!mounted) return;

      setState(() {
        _application = result;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return const Color(0xFF218653);
      case 'rejected':
        return const Color(0xFFD44848);
      case 'suspended':
        return const Color(0xFFD44848);
      default:
        return const Color(0xFFD18A19);
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Icons.verified_rounded;
      case 'rejected':
        return Icons.cancel_rounded;
      case 'suspended':
        return Icons.block_rounded;
      default:
        return Icons.hourglass_top_rounded;
    }
  }

  String _statusDescription(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return 'Congratulations! Your seller application has been approved. You can now manage your business on BASKLET.';
      case 'rejected':
        return 'Your application was rejected. Please review the reason below for more information.';
      case 'suspended':
        return 'Your seller account is currently suspended.';
      default:
        return 'Your application has been successfully submitted and is waiting for review by our team.';
    }
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 90,
              width: 90,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEEE),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: Colors.redAccent,
                size: 43,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Unable to Load Application',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: Color(0xFF342442),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _error ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: muted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadApplication,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(String status, String businessName) {
    final color = _statusColor(status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFFE6D8F2)),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 112,
            width: 112,
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                height: 83,
                width: 83,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _statusIcon(status),
                  color: color,
                  size: 48,
                ),
              ),
            ),
          ),
          const SizedBox(height: 23),
          Text(
            'SELLER APPLICATION',
            style: TextStyle(
              color: muted,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            businessName,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkPurple,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: color.withOpacity(0.20),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _statusIcon(status),
                  color: color,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _statusDescription(status),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: muted,
                height: 1.6,
                fontSize: 13,
              ),
            ),
          ),
          if (status.toLowerCase() == 'rejected' &&
              (_application?['rejection_reason']?.toString().isNotEmpty ??
                  false)) ...[
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5F5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFF4D5D5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: Color(0xFFD44848),
                        size: 20,
                      ),
                      SizedBox(width: 9),
                      Text(
                        'Review Reason',
                        style: TextStyle(
                          color: Color(0xFFB83232),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _application!['rejection_reason'].toString(),
                    style: const TextStyle(
                      color: Color(0xFF713737),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (status.toLowerCase() == 'approved') ...[
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 53,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/seller/dashboard',
                        (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.dashboard_rounded, size: 20),
                    SizedBox(width: 10),
                    Text(
                      'Go to Seller Dashboard',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 13),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: _loadApplication,
              icon: Icon(Icons.refresh_rounded, color: purple),
              label: Text(
                'Refresh Status',
                style: TextStyle(
                  color: purple,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: purple.withOpacity(0.35)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = _application?['status']?.toString() ?? 'pending';
    final businessName =
        _application?['business_name']?.toString() ?? 'Your business';

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Application Status',
          style: TextStyle(
            color: Color(0xFF342442),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: background,
        foregroundColor: darkPurple,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadApplication,
            tooltip: 'Refresh',
            icon: Icon(Icons.refresh_rounded, color: purple),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: _isLoading
          ? Center(
        child: CircularProgressIndicator(color: purple),
      )
          : _error != null
          ? _buildErrorState()
          : SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 25, 20, 35),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    purple,
                    const Color(0xFF9A64CF),
                    const Color(0xFFB58AE0),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(23),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -15,
                    top: -25,
                    child: Container(
                      height: 110,
                      width: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.09),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.storefront_rounded,
                        color: Colors.white,
                        size: 35,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Welcome to BASKLET',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Track your seller application and stay updated on your business approval.',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            _buildStatusCard(status, businessName),
            const SizedBox(height: 22),
            Text(
              'BASKLET SELLER CENTER',
              style: TextStyle(
                color: muted,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.7,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
