
import 'package:flutter/material.dart';
import '../services/support_service.dart';

class HelpSupportScreen extends StatefulWidget {
  HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final Color purple = const Color(0xFF7C3DB5);
  final Color darkPurple = const Color(0xFF54218B);
  final Color lavender = const Color(0xFFF0E5FF);
  final Color background = const Color(0xFFFBF9FE);
  final Color borderColor = const Color(0xFFDCC5F2);

  List<dynamic> tickets = [];
  bool isLoading = true;
  String? error;

  final List<Map<String, String>> faqs = [
    {
      'question': 'How can I place an order?',
      'answer': 'Browse products, add your favorite items to cart, and proceed to checkout.',
    },
    {
      'question': 'How can I track my order?',
      'answer': 'Open My Orders from your profile and tap Track Order.',
    },
    {
      'question': 'Can I cancel my order?',
      'answer': 'You can cancel eligible orders from the My Orders section.',
    },
    {
      'question': 'What payment methods are available?',
      'answer': 'BASKLET currently provides Cash on Delivery and Card Payment options.',
    },
    {
      'question': 'How can I change my address?',
      'answer': 'Go to Profile, open My Addresses, and add or edit your address.',
    },
  ];

  @override
  void initState() {
    super.initState();
    loadTickets();
  }

  Future<void> loadTickets() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final result = await SupportService.getTickets();

      if (!mounted) return;

      setState(() {
        tickets = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String formatDate(dynamic value) {
    if (value == null) return '';

    try {
      final date = DateTime.parse(value.toString()).toLocal();
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  Widget buildFaqItem(Map<String, String> faq) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 11),
      shadowColor: purple.withOpacity(0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: borderColor.withOpacity(0.75)),
      ),
      child: ExpansionTile(
        iconColor: purple,
        collapsedIconColor: const Color(0xFF81758F),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        childrenPadding: const EdgeInsets.only(bottom: 5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        title: Text(
          faq['question']!,
          style: const TextStyle(
            color: Color(0xFF54218B),
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                faq['answer']!,
                style: const TextStyle(
                  color: Color(0xFF81758F),
                  height: 1.5,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTicketItem(Map<String, dynamic> ticket) {
    final status = (ticket['status'] ?? 'Open').toString();
    final isClosed = status.toLowerCase() == 'closed';

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 11),
      shadowColor: purple.withOpacity(0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: borderColor.withOpacity(0.75)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 9,
        ),
        leading: CircleAvatar(
          backgroundColor: lavender,
          child: Icon(
            Icons.support_agent_rounded,
            color: purple,
          ),
        ),
        title: Text(
          ticket['subject']?.toString() ?? 'Support Request',
          style: const TextStyle(
            color: Color(0xFF54218B),
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ticket['category']?.toString() ?? '',
                style: const TextStyle(
                  color: Color(0xFF81758F),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Created: ${formatDate(ticket['created_at'])}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF978BA2),
                ),
              ),
              const SizedBox(height: 7),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isClosed
                      ? const Color(0xFFF0EDF3)
                      : const Color(0xFFEAF7EF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: isClosed
                        ? const Color(0xFF81758F)
                        : Colors.green.shade700,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 15,
          color: purple.withOpacity(0.7),
        ),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SupportTicketDetailScreen(
                ticketId: ticket['id'] as int,
              ),
            ),
          );

          if (mounted) {
            loadTickets();
          }
        },
      ),
    );
  }

  Widget buildTicketSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'My Support Requests',
              style: TextStyle(
                color: Color(0xFF54218B),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              onPressed: loadTickets,
              icon: Icon(Icons.refresh_rounded, color: purple),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (isLoading)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: CircularProgressIndicator(color: purple),
            ),
          )
        else if (error != null)
          Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: BorderSide(color: borderColor),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.red,
                    size: 35,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Unable to load support requests.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF54218B)),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: loadTickets,
                    child: Text(
                      'Try Again',
                      style: TextStyle(color: purple),
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (tickets.isEmpty)
            Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
                side: BorderSide(color: borderColor),
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 40,
                        color: purple.withOpacity(0.55),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No support requests yet.',
                        style: TextStyle(color: Color(0xFF81758F)),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ...tickets.map(
                  (ticket) => buildTicketItem(
                Map<String, dynamic>.from(ticket as Map),
              ),
            ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Help & Support',
          style: TextStyle(
            color: Color(0xFF54218B),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF54218B)),
      ),
      body: RefreshIndicator(
        color: purple,
        onRefresh: loadTickets,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF9B63CE),
                      Color(0xFF7C3DB5),
                      Color(0xFF642E9B),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: purple.withOpacity(0.20),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.support_agent_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'How can we help you?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'We are here to help with your shopping experience.',
                      style: TextStyle(
                        color: Color(0xFFF2E7FF),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 19),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final created = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CreateSupportTicketScreen(),
                            ),
                          );

                          if (created == true && mounted) {
                            loadTickets();
                            showMessage('Support request submitted successfully.');
                          }
                        },
                        icon: const Icon(Icons.add_rounded),
                        label: const Text(
                          'Create Support Request',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: darkPurple,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 27),
              const Text(
                'Contact Us',
                style: TextStyle(
                  color: Color(0xFF54218B),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: borderColor.withOpacity(0.75)),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: _contactIcon(Icons.email_outlined, purple),
                      title: const Text(
                        'Email Support',
                        style: TextStyle(
                          color: Color(0xFF54218B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Get help through a support request',
                        style: TextStyle(color: Color(0xFF81758F), fontSize: 12),
                      ),
                      trailing: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 15,
                        color: purple,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CreateSupportTicketScreen(),
                          ),
                        ).then((created) {
                          if (created == true) loadTickets();
                        });
                      },
                    ),
                    Divider(height: 1, color: borderColor.withOpacity(0.55)),
                    ListTile(
                      leading: _contactIcon(Icons.phone_outlined, purple),
                      title: const Text(
                        'Phone Support',
                        style: TextStyle(
                          color: Color(0xFF54218B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Contact details are not configured',
                        style: TextStyle(color: Color(0xFF81758F), fontSize: 12),
                      ),
                      trailing: Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: purple,
                      ),
                      onTap: () {
                        showMessage('Phone support contact details are not configured yet.');
                      },
                    ),
                    Divider(height: 1, color: borderColor.withOpacity(0.55)),
                    ListTile(
                      leading: _contactIcon(Icons.report_problem_outlined, purple),
                      title: const Text(
                        'Report an Issue',
                        style: TextStyle(
                          color: Color(0xFF54218B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Tell us about a problem',
                        style: TextStyle(color: Color(0xFF81758F), fontSize: 12),
                      ),
                      trailing: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 15,
                        color: purple,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CreateSupportTicketScreen(
                              initialCategory: 'Technical Issue',
                            ),
                          ),
                        ).then((created) {
                          if (created == true) loadTickets();
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 27),
              buildTicketSection(),
              const SizedBox(height: 27),
              const Text(
                'Frequently Asked Questions',
                style: TextStyle(
                  color: Color(0xFF54218B),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...faqs.map((faq) => buildFaqItem(faq)),
              const SizedBox(height: 15),
              const Center(
                child: Text(
                  'BASKLET Customer Support',
                  style: TextStyle(
                    color: Color(0xFF978BA2),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contactIcon(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: lavender,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, color: color, size: 21),
    );
  }
}

class CreateSupportTicketScreen extends StatefulWidget {
  final String? initialCategory;

  CreateSupportTicketScreen({super.key, this.initialCategory});

  @override
  State<CreateSupportTicketScreen> createState() =>
      _CreateSupportTicketScreenState();
}

class _CreateSupportTicketScreenState
    extends State<CreateSupportTicketScreen> {
  final Color purple = const Color(0xFF7C3DB5);
  final Color darkPurple = const Color(0xFF54218B);
  final Color lavender = const Color(0xFFF0E5FF);
  final Color borderColor = const Color(0xFFDCC5F2);

  final subjectController = TextEditingController();
  final messageController = TextEditingController();

  final List<String> categories = [
    'Order Issue',
    'Payment Issue',
    'Delivery Issue',
    'Product Issue',
    'Technical Issue',
    'Account Issue',
    'Other',
  ];

  String? selectedCategory;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.initialCategory ?? categories.first;
  }

  @override
  void dispose() {
    subjectController.dispose();
    messageController.dispose();
    super.dispose();
  }

  Future<void> submitTicket() async {
    final subject = subjectController.text.trim();
    final message = messageController.text.trim();

    if (subject.length < 3) {
      showMessage('Subject must contain at least 3 characters.');
      return;
    }

    if (message.length < 5) {
      showMessage('Please describe your issue in at least 5 characters.');
      return;
    }

    if (selectedCategory == null) {
      showMessage('Please select a category.');
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      await SupportService.createTicket(
        subject: subject,
        category: selectedCategory!,
        message: message,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFFAA9DB8),
        fontSize: 13,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: purple, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF9FE),
      appBar: AppBar(
        title: const Text(
          'Create Support Request',
          style: TextStyle(
            color: Color(0xFF54218B),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF54218B)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFF5EDFF),
                    Color(0xFFEDE0FC),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.support_agent_rounded,
                      color: purple,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Describe your issue and our support team will review your request.',
                      style: TextStyle(
                        color: Color(0xFF54218B),
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            const Text(
              'Subject',
              style: TextStyle(
                color: Color(0xFF54218B),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 9),
            TextField(
              controller: subjectController,
              maxLength: 200,
              decoration: _inputDecoration('Enter your issue subject'),
            ),
            const SizedBox(height: 15),
            const Text(
              'Category',
              style: TextStyle(
                color: Color(0xFF54218B),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 9),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: _inputDecoration('Select category'),
              dropdownColor: Colors.white,
              iconEnabledColor: purple,
              style: const TextStyle(
                color: Color(0xFF54218B),
                fontSize: 14,
              ),
              items: categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value;
                });
              },
            ),
            const SizedBox(height: 22),
            const Text(
              'Describe Your Issue',
              style: TextStyle(
                color: Color(0xFF54218B),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 9),
            TextField(
              controller: messageController,
              maxLength: 5000,
              maxLines: 7,
              decoration: _inputDecoration('Explain your problem in detail...').copyWith(
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 17),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : submitTicket,
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: purple.withOpacity(0.55),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 2,
                  shadowColor: purple.withOpacity(0.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: isSubmitting
                    ? const SizedBox(
                  height: 21,
                  width: 21,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Text(
                  'Submit Request',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SupportTicketDetailScreen extends StatefulWidget {
  final int ticketId;

  SupportTicketDetailScreen({super.key, required this.ticketId});

  @override
  State<SupportTicketDetailScreen> createState() =>
      _SupportTicketDetailScreenState();
}

class _SupportTicketDetailScreenState
    extends State<SupportTicketDetailScreen> {
  final Color purple = const Color(0xFF7C3DB5);
  final Color darkPurple = const Color(0xFF54218B);
  final Color lavender = const Color(0xFFF0E5FF);
  final Color borderColor = const Color(0xFFDCC5F2);

  final messageController = TextEditingController();
  final scrollController = ScrollController();

  Map<String, dynamic>? ticket;
  bool isLoading = true;
  bool isSending = false;
  bool isClosing = false;
  String? error;

  @override
  void initState() {
    super.initState();
    loadTicket();
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> loadTicket() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final result = await SupportService.getTicket(widget.ticketId);

      if (!mounted) return;

      setState(() {
        ticket = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String formatDate(dynamic value) {
    if (value == null) return '';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      return '${date.day}/${date.month}/${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return value.toString();
    }
  }

  bool get isClosed {
    return (ticket?['status'] ?? '').toString().toLowerCase() == 'closed';
  }

  Future<void> sendMessage() async {
    final message = messageController.text.trim();

    if (message.isEmpty) {
      showMessage('Please enter a message.');
      return;
    }

    setState(() {
      isSending = true;
    });

    try {
      final result = await SupportService.sendMessage(
        ticketId: widget.ticketId,
        message: message,
      );

      if (!mounted) return;

      messageController.clear();

      setState(() {
        ticket = result;
      });

      showMessage('Message sent successfully.');

      await loadTicket();
    } catch (e) {
      if (!mounted) return;
      showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          isSending = false;
        });
      }
    }
  }

  Future<void> closeTicket() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: Text(
          'Close Support Request',
          style: TextStyle(color: darkPurple, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to close this support request?',
          style: TextStyle(color: Color(0xFF81758F)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF81758F)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: purple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Close Request'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      isClosing = true;
    });

    try {
      final result = await SupportService.closeTicket(widget.ticketId);

      if (!mounted) return;

      setState(() {
        ticket = result;
      });

      showMessage('Support request closed successfully.');
    } catch (e) {
      if (!mounted) return;
      showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          isClosing = false;
        });
      }
    }
  }

  Widget buildMessage(Map<String, dynamic> message) {
    final senderRole = (message['sender_role'] ?? '').toString();
    final isCustomer = senderRole.toLowerCase() == 'customer' ||
        senderRole.toLowerCase() == 'user';

    return Align(
      alignment: isCustomer
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 310),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: isCustomer
              ? const LinearGradient(
            colors: [
              Color(0xFF8E51C4),
              Color(0xFF7C3DB5),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : null,
          color: isCustomer ? null : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: Radius.circular(isCustomer ? 15 : 4),
            bottomRight: Radius.circular(isCustomer ? 4 : 15),
          ),
          border: isCustomer
              ? null
              : Border.all(color: borderColor.withOpacity(0.8)),
          boxShadow: [
            BoxShadow(
              color: purple.withOpacity(0.07),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isCustomer ? 'You' : 'Support Team',
              style: TextStyle(
                color: isCustomer ? const Color(0xFFEAD8FF) : purple,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              message['message']?.toString() ?? '',
              style: TextStyle(
                color: isCustomer ? Colors.white : const Color(0xFF54218B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              formatDate(message['created_at']),
              style: TextStyle(
                color: isCustomer
                    ? const Color(0xFFEAD8FF)
                    : const Color(0xFF978BA2),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTicketContent() {
    final messages = List<dynamic>.from(ticket?['messages'] ?? []);

    messages.sort((a, b) {
      final first = DateTime.tryParse(
        a['created_at']?.toString() ?? '',
      );
      final second = DateTime.tryParse(
        b['created_at']?.toString() ?? '',
      );

      if (first == null || second == null) return 0;
      return first.compareTo(second);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFF5EDFF),
                Color(0xFFFFFFFF),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: borderColor.withOpacity(0.85)),
            boxShadow: [
              BoxShadow(
                color: purple.withOpacity(0.07),
                blurRadius: 13,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ticket?['subject']?.toString() ?? 'Support Request',
                style: TextStyle(
                  color: darkPurple,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'Category: ${ticket?['category'] ?? ''}',
                style: const TextStyle(
                  color: Color(0xFF81758F),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text(
                    'Status: ',
                    style: TextStyle(color: Color(0xFF81758F)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isClosed
                          ? const Color(0xFFF0EDF3)
                          : const Color(0xFFEAF7EF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      ticket?['status']?.toString() ?? '',
                      style: TextStyle(
                        color: isClosed
                            ? const Color(0xFF81758F)
                            : Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Created: ${formatDate(ticket?['created_at'])}',
                style: const TextStyle(
                  color: Color(0xFF978BA2),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const Text(
          'Conversation',
          style: TextStyle(
            color: Color(0xFF54218B),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        if (messages.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No messages available.',
                style: TextStyle(color: purple.withOpacity(0.65)),
              ),
            ),
          )
        else
          ...messages.map(
                (message) => buildMessage(
              Map<String, dynamic>.from(message as Map),
            ),
          ),
        const SizedBox(height: 15),
        if (!isClosed) ...[
          const Text(
            'Send a Message',
            style: TextStyle(
              color: Color(0xFF54218B),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: messageController,
            maxLines: 4,
            maxLength: 5000,
            decoration: InputDecoration(
              hintText: 'Write your message...',
              hintStyle: const TextStyle(
                color: Color(0xFFAA9DB8),
                fontSize: 13,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.all(15),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide(color: purple, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isSending ? null : sendMessage,
              icon: const Icon(Icons.send_rounded, size: 18),
              label: isSending
                  ? const Text('Sending...')
                  : const Text('Send Message'),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isClosing ? null : closeTicket,
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: isClosing
                  ? const Text('Closing...')
                  : const Text('Close Support Request'),
              style: OutlinedButton.styleFrom(
                foregroundColor: purple,
                side: BorderSide(color: borderColor),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ] else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: lavender,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: const Text(
              'This support request is closed. You cannot send additional messages.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF54218B),
                height: 1.4,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF9FE),
      appBar: AppBar(
        title: const Text(
          'Support Request',
          style: TextStyle(
            color: Color(0xFF54218B),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF54218B)),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: loadTicket,
            icon: Icon(Icons.refresh_rounded, color: purple),
          ),
        ],
      ),
      body: isLoading
          ? Center(
        child: CircularProgressIndicator(color: purple),
      )
          : error != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.red,
                size: 40,
              ),
              const SizedBox(height: 12),
              const Text(
                'Unable to load this support request.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF54218B)),
              ),
              TextButton(
                onPressed: loadTicket,
                child: Text(
                  'Try Again',
                  style: TextStyle(color: purple),
                ),
              ),
            ],
          ),
        ),
      )
          : RefreshIndicator(
        color: purple,
        onRefresh: loadTicket,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          child: buildTicketContent(),
        ),
      ),
    );
  }
}
