import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';

/// Opening screen: lavender page, the flower on a white card (original colours,
/// shades of purple only), same look as the web / Android native splash.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            const BrandMark(size: 120),
            const SizedBox(height: 22),
            Text(
              context.l10n.appName,
              style: const TextStyle(
                color: AppColors.darkPurple,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.l10n.appTagline,
              style: const TextStyle(color: AppColors.textLight),
            ),
            const Spacer(),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.violet,
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
