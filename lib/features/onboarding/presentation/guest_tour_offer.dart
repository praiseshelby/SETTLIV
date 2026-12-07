import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/adaptive_presenter.dart';

/// Existing new-user onboarding tour choice dialog, reused verbatim for guests
/// after entering the explore dashboard.
Future<String?> showGuestTourOfferDialog(BuildContext context) {
  return AdaptivePresenter.show<String>(
    context: context,
    title: 'Want a one-minute tour?',
    maxWidth: 420,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'See how Settliv works before you dive in.',
            style: AppTypography.body.copyWith(
              color: context.settliv.muted,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: context.settliv.primaryButtonBg,
                foregroundColor: context.settliv.primaryButtonText,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              onPressed: () => Navigator.of(context).pop('tour'),
              child: const Text(
                'Take the tour',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 48,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop('skip'),
              child: Text(
                'Skip to app',
                style: AppTypography.bodySemiBold.copyWith(
                  color: context.settliv.muted,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
