
import 'package:flutter/material.dart';

class AccountTypeScreen extends StatelessWidget {
  const AccountTypeScreen({super.key});

  void _continue(BuildContext context, String type) {
    Navigator.pushNamed(
      context,
      '/login',
      arguments: type,
    );
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF7C3DB5);
    const darkPurple = Color(0xFF54218B);
    const lavender = Color(0xFFF0E5FF);
    const background = Color(0xFFFBF9FE);

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  const SizedBox(height: 35),

                  Container(
                    height: 105,
                    width: 105,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF9D65D0),
                          Color(0xFF7C3DB5),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: purple.withOpacity(0.22),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.shopping_bag_rounded,
                      size: 58,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Welcome to BASKLET',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      color: darkPurple,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Choose how you want to use BASKLET',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF81758F),
                    ),
                  ),

                  const SizedBox(height: 42),

                  _accountCard(
                    context,
                    title: 'Continue as Buyer',
                    subtitle: 'Discover products and shop online.',
                    icon: Icons.shopping_cart_outlined,
                    type: 'buyer',
                  ),

                  const SizedBox(height: 20),

                  _accountCard(
                    context,
                    title: 'Continue as Seller',
                    subtitle: 'Create your store and sell products.',
                    icon: Icons.storefront_outlined,
                    type: 'seller',
                  ),

                  const SizedBox(height: 35),

                  const Text(
                    'Your shopping journey starts here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9A8DA7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _accountCard(
      BuildContext context, {
        required String title,
        required String subtitle,
        required IconData icon,
        required String type,
      }) {
    const purple = Color(0xFF7C3DB5);
    const darkPurple = Color(0xFF54218B);

    return InkWell(
      onTap: () => _continue(context, type),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(21),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: const Color(0xFFDCC5F2),
            width: 1.2,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: purple.withOpacity(0.09),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 58,
              width: 58,
              decoration: BoxDecoration(
                color: const Color(0xFFF0E5FF),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(
                icon,
                size: 31,
                color: purple,
              ),
            ),

            const SizedBox(width: 17),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: darkPurple,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: Color(0xFF81758F),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFF0E5FF),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: purple,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
