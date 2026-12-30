import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:Kenz/l10n/app_localizations.dart';
import 'package:Kenz/view_models/notifications_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  String _formatTime(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GlassAppBar(
        title: Text(AppLocalizations.of(context)!.notifications),
        actions: [
          Consumer<NotificationsViewModel>(
            builder: (context, notificationsVm, _) {
              if (notificationsVm.unreadCount == 0) {
                return const SizedBox.shrink();
              }
              return TextButton(
                onPressed: notificationsVm.markAllAsRead,
                child: Text(
                  AppLocalizations.of(context)!.mark_all_read,
                  style: const TextStyle(color: Color(0xff4E0189)),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<NotificationsViewModel>(
        builder: (context, notificationsVm, _) {
          final items = notificationsVm.notifications;
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 72,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppLocalizations.of(context)!.no_notifications,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => notificationsVm.markAsRead(item.id),
                child: GlassSurface(
                  padding: const EdgeInsets.all(14),
                  borderRadius: BorderRadius.circular(14),
                  blurIntensity: 12,
                  opacity: item.isRead
                      ? (isDark ? 0.56 : 0.72)
                      : (isDark ? 0.32 : 0.12),
                  tintColor: item.isRead
                      ? (isDark ? const Color(0xff1E1E1E) : Colors.white)
                      : const Color(0xff4E0189),
                  elevated: false,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(
                          0xff4E0189,
                        ).withValues(alpha: 0.12),
                        child: const Icon(
                          Icons.notifications_active_outlined,
                          color: Color(0xff4E0189),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: item.isRead
                                          ? FontWeight.w500
                                          : FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  _formatTime(item.createdAt),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.body,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!item.isRead) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(top: 6),
                          decoration: const BoxDecoration(
                            color: Color(0xff4E0189),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
