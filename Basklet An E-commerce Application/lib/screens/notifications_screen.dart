
import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final Color purple = const Color(0xFF7C3DB5);
  final Color darkPurple = const Color(0xFF54218B);
  final Color lavender = const Color(0xFFF0E5FF);
  final Color background = const Color(0xFFFBF9FE);
  final Color borderColor = const Color(0xFFDCC5F2);

  List<Map<String, dynamic>> notifications = [];

  bool isLoading = true;
  bool isUpdating = false;
  String? error;

  int get unreadCount {
    return notifications.where((item) {
      return item['is_read'] == false;
    }).length;
  }

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final response = await NotificationService.getNotifications();

      final rawNotifications = response['notifications'];

      if (rawNotifications is! List) {
        throw Exception('Invalid notifications list.');
      }

      final loadedNotifications = rawNotifications.map((item) {
        return Map<String, dynamic>.from(item);
      }).toList();

      loadedNotifications.sort((a, b) {
        final first = DateTime.tryParse(
          a['created_at']?.toString() ?? '',
        );

        final second = DateTime.tryParse(
          b['created_at']?.toString() ?? '',
        );

        if (first == null && second == null) return 0;
        if (first == null) return 1;
        if (second == null) return -1;

        return second.compareTo(first);
      });

      if (!mounted) return;

      setState(() {
        notifications = loadedNotifications;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  String formatTime(dynamic value) {
    if (value == null) return 'Time unavailable';

    try {
      final date = DateTime.parse(value.toString()).toLocal();
      final difference = DateTime.now().difference(date);

      if (difference.isNegative) {
        return 'Just now';
      }

      if (difference.inSeconds < 60) {
        return 'Just now';
      }

      if (difference.inMinutes < 60) {
        return '${difference.inMinutes} min ago';
      }

      if (difference.inHours < 24) {
        return '${difference.inHours} hours ago';
      }

      if (difference.inDays == 1) {
        return 'Yesterday';
      }

      if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      }

      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  IconData notificationIcon(Map<String, dynamic> notification) {
    final type = (notification['notification_type'] ?? '')
        .toString()
        .toLowerCase();

    final title = (notification['title'] ?? '').toString().toLowerCase();

    if (type.contains('deliver') || title.contains('deliver')) {
      return Icons.check_circle_outline;
    }

    if (type.contains('ship') ||
        type.contains('tracking') ||
        title.contains('ship')) {
      return Icons.local_shipping_outlined;
    }

    if (type.contains('order') ||
        title.contains('order') ||
        title.contains('confirm')) {
      return Icons.receipt_long_outlined;
    }

    if (type.contains('offer') ||
        type.contains('promotion') ||
        title.contains('offer')) {
      return Icons.local_offer_outlined;
    }

    if (type.contains('payment') || title.contains('payment')) {
      return Icons.payment_outlined;
    }

    if (type.contains('support') || title.contains('support')) {
      return Icons.support_agent_outlined;
    }

    return Icons.notifications_outlined;
  }

  Color notificationColor(Map<String, dynamic> notification) {
    final type = (notification['notification_type'] ?? '')
        .toString()
        .toLowerCase();

    final title = (notification['title'] ?? '').toString().toLowerCase();

    if (type.contains('deliver') || title.contains('deliver')) {
      return Colors.green;
    }

    if (type.contains('ship') || title.contains('ship')) {
      return Colors.blue;
    }

    if (type.contains('order') || title.contains('order')) {
      return Colors.orange;
    }

    if (type.contains('offer') || title.contains('offer')) {
      return purple;
    }

    if (type.contains('payment')) {
      return Colors.teal;
    }

    if (type.contains('support')) {
      return Colors.indigo;
    }

    return purple;
  }

  Future<void> markAsRead(int index) async {
    final notification = notifications[index];

    if (notification['is_read'] == true) return;

    final id = notification['id'];

    if (id is! num) return;

    try {
      final updated = await NotificationService.markAsRead(id.toInt());

      if (!mounted) return;

      setState(() {
        notifications[index] = updated;
      });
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

  Future<void> markAllAsRead() async {
    if (unreadCount == 0 || isUpdating) return;

    setState(() {
      isUpdating = true;
    });

    try {
      await NotificationService.markAllAsRead();

      if (!mounted) return;

      setState(() {
        for (final notification in notifications) {
          notification['is_read'] = true;
        }
        isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('All notifications marked as read.'),
          backgroundColor: purple,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  Future<void> deleteNotification(int index) async {
    final notification = notifications[index];
    final id = notification['id'];

    if (id is! num) return;

    try {
      await NotificationService.deleteNotification(id.toInt());

      if (!mounted) return;

      setState(() {
        notifications.removeAt(index);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Notification deleted.'),
          backgroundColor: purple,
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
    }
  }

  Future<void> clearAll() async {
    if (notifications.isEmpty || isUpdating) return;

    setState(() {
      isUpdating = true;
    });

    try {
      await NotificationService.deleteAllNotifications();

      if (!mounted) return;

      setState(() {
        notifications.clear();
        isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('All notifications deleted.'),
          backgroundColor: purple,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  void confirmClearAll() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: borderColor),
        ),
        title: Text(
          'Clear All Notifications?',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: darkPurple,
          ),
        ),
        content: const Text(
          'Are you sure you want to delete all notifications? This action cannot be undone.',
          style: TextStyle(
            color: Color(0xFF81758F),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF81758F)),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              clearAll();
            },
            child: const Text(
              'Clear All',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(27),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFF4EBFF),
                  Color(0xFFE8D8FA),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(color: borderColor),
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 65,
              color: purple,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'No Notifications',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: darkPurple,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'You are all caught up!',
            style: TextStyle(
              color: Color(0xFF81758F),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEEE),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: Colors.redAccent,
                size: 40,
              ),
            ),
            const SizedBox(height: 17),
            Text(
              'Unable to load notifications',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: darkPurple,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error ?? 'Please try again.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF81758F),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: loadNotifications,
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildNotificationCard(int index) {
    final notification = notifications[index];

    final isRead = notification['is_read'] == true;
    final color = notificationColor(notification);
    final icon = notificationIcon(notification);

    return Card(
      color: isRead ? Colors.white : const Color(0xFFFAF6FF),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 13),
      shadowColor: purple.withOpacity(0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isRead
              ? borderColor.withOpacity(0.7)
              : const Color(0xFFCBA9E8),
          width: isRead ? 1 : 1.2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => markAsRead(index),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 47,
                height: 47,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.11),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 23,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification['title']?.toString() ?? 'Notification',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: darkPurple,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      notification['message']?.toString() ?? '',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF81758F),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 13,
                          color: Color(0xFF978BA2),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            formatTime(notification['created_at']),
                            style: const TextStyle(
                              color: Color(0xFF978BA2),
                              fontSize: 11,
                            ),
                          ),
                        ),
                        if (!isRead)
                          TextButton(
                            onPressed: () => markAsRead(index),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: const Size(0, 30),
                              tapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Mark as read',
                              style: TextStyle(
                                color: purple,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Column(
                children: [
                  if (!isRead)
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: purple,
                        shape: BoxShape.circle,
                      ),
                    )
                  else
                    const SizedBox(height: 9),
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: Color(0xFF978BA2),
                      size: 20,
                    ),
                    onSelected: (value) {
                      if (value == 'delete') {
                        deleteNotification(index);
                      } else if (value == 'read') {
                        markAsRead(index);
                      }
                    },
                    itemBuilder: (context) => [
                      if (!isRead)
                        const PopupMenuItem(
                          value: 'read',
                          child: Text('Mark as read'),
                        ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: darkPurple),
        title: Text(
          'Notifications',
          style: TextStyle(
            color: darkPurple,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (!isLoading && notifications.isNotEmpty)
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, color: purple),
              onSelected: (value) {
                if (value == 'read') {
                  markAllAsRead();
                } else if (value == 'clear') {
                  confirmClearAll();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'read',
                  enabled: unreadCount > 0,
                  child: const Text('Mark all as read'),
                ),
                const PopupMenuItem(
                  value: 'clear',
                  child: Text(
                    'Clear all',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: isLoading
          ? Center(
        child: CircularProgressIndicator(color: purple),
      )
          : error != null
          ? buildError()
          : notifications.isEmpty
          ? buildEmptyState()
          : Column(
        children: [
          if (unreadCount > 0)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 5),
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 13,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFF3E9FF),
                    Color(0xFFEDE0FC),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    color: purple,
                    size: 20,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      '$unreadCount unread notifications',
                      style: TextStyle(
                        color: darkPurple,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (isUpdating)
                    SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: purple,
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: loadNotifications,
              color: purple,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  return buildNotificationCard(index);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
