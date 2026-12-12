import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../models/loyalty.dart';
import '../../providers/auth_provider.dart';
import '../../providers/loyalty_provider.dart';

class LoyaltyScreen extends StatefulWidget {
  const LoyaltyScreen({super.key});

  @override
  State<LoyaltyScreen> createState() => _LoyaltyScreenState();
}

class _LoyaltyScreenState extends State<LoyaltyScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LoyaltyProvider>().load();
    });
  }

  String _tierLabel(BuildContext context, String tier) {
    return switch (tier) {
      'GOLD' => context.l10n.tierGold,
      'SILVER' => context.l10n.tierSilver,
      _ => context.l10n.tierBronze,
    };
  }

  Color _tierColor(String tier) {
    return switch (tier) {
      'GOLD' => AppColors.tierGold,
      'SILVER' => AppColors.tierSilver,
      _ => AppColors.tierBronze,
    };
  }

  Future<void> _redeem(LoyaltyAccount account, LoyaltyReward reward) async {
    final loyalty = context.read<LoyaltyProvider>();
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final copiedMessage = context.l10n.codeCopied;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.redeemConfirmTitle(reward.pointsCost)),
        content: Text(context.l10n.redeemConfirmBody(reward.percent)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.redeem),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    final code = await loyalty.redeem(reward.pointsCost);
    if (!mounted) {
      return;
    }
    if (code == null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            loyalty.error ?? context.l10n.notEnoughPoints,
          ),
        ),
      );
      return;
    }
    await auth.refreshUser();
    if (!mounted) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.redeemSuccessTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.redeemSuccessBody(code)),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                code,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
              messenger.showSnackBar(
                SnackBar(content: Text(copiedMessage)),
              );
            },
            child: Text(context.l10n.copyCode),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.l10n.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loyalty = context.watch<LoyaltyProvider>();
    final account = loyalty.account;
    final points = account?.points ?? 0;
    final tier = account?.tier ?? 'BRONZE';
    final goal = tier == 'GOLD' ? 800 : (tier == 'SILVER' ? 800 : 300);
    final progress = goal <= 0 ? 1.0 : (points / goal).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.loyaltyTitle)),
      body: RefreshIndicator(
        onRefresh: loyalty.load,
        child: loyalty.loading && account == null
            ? LoadingState(label: context.l10n.loading)
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  CenteredBox(
                    maxWidth: 760,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.all(16),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.darkPurple,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _tierColor(tier),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.workspace_premium_outlined,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          _tierLabel(context, tier),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  const Icon(
                                    Icons.stars_outlined,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                '$points',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 40,
                                  fontWeight: FontWeight.w800,
                                  height: 1,
                                ),
                              ),
                              Text(
                                context.l10n.pointsLabel,
                                style: const TextStyle(
                                  color: AppColors.onDarkMuted,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 14),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 8,
                                  backgroundColor: AppColors.darkAccent,
                                  valueColor: const AlwaysStoppedAnimation(
                                    AppColors.promoBanner,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                account == null || account.nextTierPoints == 0
                                    ? context.l10n.tierGold
                                    : context.l10n.loyaltyNextTier(
                                        account.nextTierPoints,
                                        tier == 'BRONZE'
                                            ? context.l10n.tierSilver
                                            : context.l10n.tierGold,
                                      ),
                                style: const TextStyle(
                                  color: AppColors.onDarkMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            context.l10n.loyaltySubtitle,
                            style: const TextStyle(
                              color: AppColors.textLight,
                              height: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SectionTitle(context.l10n.loyaltyRewards),
                        ),
                        const SizedBox(height: 10),
                        if (account == null || account.rewards.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              context.l10n.loyaltyEmpty,
                              style: const TextStyle(color: AppColors.textLight),
                            ),
                          )
                        else
                          ...account.rewards.map((reward) {
                            final canRedeem = points >= reward.pointsCost;
                            return Container(
                              margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.lavender,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.local_offer_outlined,
                                      color: AppColors.violet,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          context.l10n.loyaltyRewardDesc(
                                            reward.percent,
                                            reward.code,
                                          ),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          context.l10n.pointsShort(reward.pointsCost),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textLight,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: canRedeem && !loyalty.redeeming
                                        ? () => _redeem(account, reward)
                                        : null,
                                    child: Text(context.l10n.redeem),
                                  ),
                                ],
                              ),
                            );
                          }),
                        if (loyalty.error != null)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              loyalty.error!,
                              style: const TextStyle(color: AppColors.sale),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
