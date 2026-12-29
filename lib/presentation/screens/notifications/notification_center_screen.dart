import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/datasources/linklens_mock_data.dart';
import '../../../domain/entities/linklens_models.dart';
import '../../app/linklens_providers.dart';
import '../../common/glass_card.dart';

class NotificationCenterScreen extends ConsumerStatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  ConsumerState<NotificationCenterScreen> createState() => _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends ConsumerState<NotificationCenterScreen> {
  String _activeCategory = 'All';
  late List<PublicNotificationItem> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = List.from(LinkLensMockData.publicNotifications);
  }

  @override
  Widget build(BuildContext context) {
    final apiNotificationsAsync = ref.watch(notificationsListProvider);

    final allNotifications = List<PublicNotificationItem>.from(_notifications);
    if (apiNotificationsAsync.hasValue && apiNotificationsAsync.value!.isNotEmpty) {
      for (final apiNotif in apiNotificationsAsync.value!) {
        if (!allNotifications.any((n) => n.id == apiNotif.id)) {
          allNotifications.insert(0, PublicNotificationItem(
            id: apiNotif.id,
            title: apiNotif.title,
            description: apiNotif.message,
            timestamp: 'Recent',
            platform: 'FASTAPI',
            category: apiNotif.notificationType == 'verification' ? 'Verification' : 'Project',
            isRead: apiNotif.isRead,
          ));
        }
      }
    }

    final filtered = allNotifications.where((n) {
      if (_activeCategory == 'All') return true;
      return n.category.toLowerCase() == _activeCategory.toLowerCase();
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.obsidianBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'PUBLIC ACTIVITY NOTIFICATIONS',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textHighEmphasis,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Updates on saved profiles, public repository tags, and video publications.',
                          style: TextStyle(fontSize: 13, color: AppTheme.textMediumEmphasis),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: AppTheme.secondaryNeon),
                    icon: const Icon(Icons.done_all, size: 16),
                    label: const Text('Mark all as read'),
                    onPressed: () async {
                      setState(() {
                        _notifications = _notifications.map((n) => PublicNotificationItem(
                          id: n.id,
                          title: n.title,
                          description: n.description,
                          timestamp: n.timestamp,
                          platform: n.platform,
                          category: n.category,
                          isRead: true,
                        )).toList();
                      });
                      if (apiNotificationsAsync.hasValue) {
                        for (final n in apiNotificationsAsync.value!) {
                          try {
                            await ref.read(linklensRepositoryProvider).markNotificationRead(n.id);
                          } catch (_) {}
                        }
                        ref.invalidate(notificationsListProvider);
                      }
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('All public activity alerts marked as read.')),
                        );
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Strict Privacy Rule Alert Banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.darkCanvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.accentEmerald.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: AppTheme.accentEmerald, size: 20),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Strict Privacy Policy: LINKLENS notifications strictly report publicly indexed web events (e.g. YouTube uploads, GitHub releases). We never monitor private messages or unannounced personal status.',
                        style: TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Filter Chips
              Wrap(
                spacing: 8,
                children: ['All', 'Video', 'Project', 'Verification', 'Article'].map((cat) {
                  final isSelected = _activeCategory == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (val) {
                      if (val) setState(() => _activeCategory = cat);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Notifications List
              if (filtered.isEmpty) ...[
                GlassCard(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          const Icon(Icons.notifications_off_outlined, size: 48, color: AppTheme.textLowEmphasis),
                          const SizedBox(height: 12),
                          const Text('No public notifications found in this category', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('LINKLENS will alert you when new public data is indexed.', style: TextStyle(color: AppTheme.textLowEmphasis, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
              ] else ...[
                ...filtered.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: GlassCard(
                      borderColor: item.isRead ? AppTheme.darkCardBorder : AppTheme.primaryNeon.withValues(alpha: 0.4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.darkCanvas,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppTheme.darkCardBorder),
                            ),
                            child: Icon(_getCategoryIcon(item.category), color: _getCategoryColor(item.category), size: 22),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppTheme.darkCanvas,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            item.platform.toUpperCase(),
                                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.secondaryNeon),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        if (!item.isRead)
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              color: AppTheme.primaryNeon,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                      ],
                                    ),
                                    Text(item.timestamp, style: const TextStyle(fontSize: 12, color: AppTheme.textLowEmphasis)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  item.title,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textHighEmphasis),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.description,
                                  style: const TextStyle(fontSize: 13, color: AppTheme.textMediumEmphasis, height: 1.4),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton.icon(
                                      style: TextButton.styleFrom(foregroundColor: AppTheme.secondaryNeon),
                                      icon: const Icon(Icons.open_in_new, size: 14),
                                      label: const Text('Inspect Public Record', style: TextStyle(fontSize: 12)),
                                      onPressed: () {
                                        ref.read(activeEvidenceProvider.notifier).state = LinkLensMockData.evYouTubeFlutter;
                                        ref.read(isEvidenceDrawerOpenProvider.notifier).state = true;
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'video':
        return Icons.play_circle_outline;
      case 'project':
        return Icons.code;
      case 'verification':
        return Icons.verified_user_outlined;
      case 'article':
        return Icons.article_outlined;
      default:
        return Icons.notifications_none;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'video':
        return AppTheme.accentRose;
      case 'project':
        return AppTheme.accentEmerald;
      case 'verification':
        return AppTheme.secondaryNeon;
      case 'article':
        return AppTheme.primaryNeon;
      default:
        return AppTheme.textMediumEmphasis;
    }
  }
}
