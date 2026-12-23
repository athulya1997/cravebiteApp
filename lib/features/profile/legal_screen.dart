import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';

class LegalScreen extends StatelessWidget {
  final String type; // 'privacy' or 'terms'

  const LegalScreen({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final isPrivacy = type == 'privacy';
    return Scaffold(
      appBar: AppBar(
        title: Text(isPrivacy ? 'Privacy Policy' : 'Terms & Conditions'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Text(
          isPrivacy ? AppStrings.privacyPolicy : AppStrings.termsConditions,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
        ),
      ),
    );
  }
}
