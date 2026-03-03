import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/profile_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../services/auth_service.dart';
import '../auth/phone_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final txNotifier = ref.read(transactionProvider.notifier);
    ref.watch(transactionProvider);
    final totalTx = ref.read(transactionProvider).length;
    final totalIncome = txNotifier.totalIncome;
    final totalExpense = txNotifier.totalExpense;

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: Text('Profile', style: AppTextStyles.headlineMedium),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // Avatar & Name
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppColors.darkGradient,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () => _showEmojiPicker(context, ref),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Center(
                        child: Text(
                          profile.emoji,
                          style: const TextStyle(fontSize: 44),
                        ),
                      ),
                    ),
                  ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
                  const Gap(12),
                  Text(
                    profile.name,
                    style: AppTextStyles.displaySmall.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    'BudgetBee Member',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),
            // Stats Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _StatCard(
                    label: 'Transactions',
                    value: '$totalTx',
                    icon: Icons.receipt_long_rounded,
                    color: AppColors.info,
                  ),
                  const Gap(12),
                  _StatCard(
                    label: 'Total Income',
                    value: CurrencyFormatter.formatCompact(totalIncome),
                    icon: Icons.arrow_downward_rounded,
                    color: AppColors.income,
                  ),
                  const Gap(12),
                  _StatCard(
                    label: 'Total Spent',
                    value: CurrencyFormatter.formatCompact(totalExpense),
                    icon: Icons.arrow_upward_rounded,
                    color: AppColors.expense,
                  ),
                ],
              ),
            ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
            const Gap(24),
            // Settings Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Settings', style: AppTextStyles.headlineSmall),
                  const Gap(12),
                  _SettingsTile(
                    icon: Icons.person_outline_rounded,
                    label: 'Change Name',
                    subtitle: profile.name,
                    color: AppColors.primary,
                    onTap: () => _showEditName(context, ref, profile.name),
                  ),
                  const Gap(8),
                  _SettingsTile(
                    icon: Icons.emoji_emotions_outlined,
                    label: 'Change Avatar',
                    subtitle: 'Pick an emoji',
                    color: AppColors.warning,
                    onTap: () => _showEmojiPicker(context, ref),
                  ),
                  const Gap(24),
                  Text('App Info', style: AppTextStyles.headlineSmall),
                  const Gap(12),
                  _SettingsTile(
                    icon: Icons.info_outline_rounded,
                    label: 'Version',
                    subtitle: '1.0.0',
                    color: AppColors.info,
                    onTap: null,
                  ),
                  const Gap(8),
                  _SettingsTile(
                    icon: Icons.favorite_outline_rounded,
                    label: 'Made with 💚 by BudgetBee',
                    subtitle: 'For students & office workers',
                    color: AppColors.income,
                    onTap: null,
                  ),
                  const Gap(24),
                  // Logout
                  _SettingsTile(
                    icon: Icons.logout_rounded,
                    label: 'Logout',
                    subtitle: 'Sign out of your account',
                    color: AppColors.expense,
                    onTap: () => _confirmLogout(context),
                  ),
                ],
              ),
            ).animate(delay: 300.ms).fadeIn(duration: 400.ms),
            const Gap(100),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await AuthService.signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const PhoneScreen()),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.expense),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showEditName(BuildContext context, WidgetRef ref, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Change Name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Enter your name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                await ref.read(profileProvider.notifier).setName(name);
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showEmojiPicker(BuildContext context, WidgetRef ref) {
    const emojis = [
      '🐝',
      '😊',
      '🦁',
      '🐼',
      '🐨',
      '🦊',
      '🐸',
      '🤖',
      '👨‍💻',
      '👩‍💼',
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Pick your avatar', style: AppTextStyles.headlineMedium),
            const Gap(20),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: emojis
                  .map(
                    (e) => GestureDetector(
                      onTap: () async {
                        await ref.read(profileProvider.notifier).setEmoji(e);
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.softGreen,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(e, style: const TextStyle(fontSize: 30)),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const Gap(20),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const Gap(8),
            Text(
              value,
              style: AppTextStyles.labelLarge,
              overflow: TextOverflow.ellipsis,
            ),
            const Gap(2),
            Text(
              label,
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label, subtitle;
  final Color color;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Gap(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTextStyles.labelLarge),
                    Text(subtitle, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textLight,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
