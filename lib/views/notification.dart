// ignore_for_file: curly_braces_in_flow_control_structures, prefer_typing_uninitialized_variables, use_build_context_synchronously, unnecessary_null_comparison

import 'package:date_format/date_format.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:robus/constant.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:intl/intl.dart' as intl;

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  bool _isLoading = false;
  int _selectedFilter = 0; // 0: Toutes, 1: Non lues, 2: Lues
  final List<String> _filterOptions = ['Toutes', 'Non lues', 'Lues'];

  Future<void> update(String id) async {
    setState(() => _isLoading = true);
    try {
      final data = await _databaseHelper.markAsRead(id);
      final notification = Provider.of<CombineProvider>(context, listen: false);
      if (data['success'] == true) notification.modifyNotification(data);
    } catch (e) {
      debugPrint('Erreur lors de la mise à jour de la notification: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> markAllAsRead() async {
    setState(() => _isLoading = true);
    try {
      final notification = Provider.of<CombineProvider>(context, listen: false);
      final unreadNotifications = notification.notifications
          .where((n) => n.readAt == '')
          .toList();

      for (var notif in unreadNotifications) {
        final data = await _databaseHelper.markAsRead(notif.id);
        if (data['success'] == true) {
          notification.modifyNotification(data);
        }
      }

      // Afficher un snackbar de confirmation
      if (unreadNotifications.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${unreadNotifications.length} notifications marquées comme lues',
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint('Erreur lors du marquage de toutes les notifications: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String convert(String date) {
    try {
      final convert = DateTime.parse(date);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final notificationDate = DateTime(
        convert.year,
        convert.month,
        convert.day,
      );

      // Liste des mois en français
      const List<String> months = [
        'janvier',
        'février',
        'mars',
        'avril',
        'mai',
        'juin',
        'juillet',
        'août',
        'septembre',
        'octobre',
        'novembre',
        'décembre',
      ];

      String formattedDate;

      if (notificationDate == today) {
        formattedDate = "Aujourd'hui à ${formatDate(convert, [HH, ':', nn])}";
      } else if (notificationDate == yesterday) {
        formattedDate = "Hier à ${formatDate(convert, [HH, ':', nn])}";
      } else {
        formattedDate =
            "${convert.day} ${months[convert.month - 1]} ${convert.year} à ${formatDate(convert, [HH, ':', nn])}";
      }

      return formattedDate;
    } catch (e) {
      return date;
    }
  }

  List<dynamic> _filterNotifications(List<dynamic> notifications) {
    switch (_selectedFilter) {
      case 1: // Non lues
        return notifications.where((n) => n.readAt == '').toList();
      case 2: // Lues
        return notifications.where((n) => n.readAt != '').toList();
      default: // Toutes
        return notifications;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDarkMode = theme.brightness == Brightness.dark;

    final notificationProvider = Provider.of<CombineProvider>(context);
    final notifications = notificationProvider.notifications;
    final filteredNotifications = _filterNotifications(notifications);

    final unreadCount = notifications.where((n) => n.readAt == '').length;

    return Scaffold(
      backgroundColor: isDarkMode
          ? const Color(0xFF121212)
          : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeader(context, theme, unreadCount),
            ),

            SliverToBoxAdapter(
              child: _buildFilters(context, theme, isDarkMode),
            ),

            // Liste des notifications
            if (_isLoading && filteredNotifications.isEmpty)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filteredNotifications.isEmpty)
              SliverFillRemaining(
                child: _buildEmptyState(context, theme, isDarkMode),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final notification = filteredNotifications[index];
                  final isLast = index == filteredNotifications.length - 1;

                  return _buildNotificationCard(
                    context,
                    notification,
                    theme,
                    isDarkMode,
                    size,
                    isLast,
                  );
                }, childCount: filteredNotifications.length),
              ),
          ],
        ),
      ),

      floatingActionButton: unreadCount > 0
          ? FloatingActionButton.extended(
              onPressed: markAllAsRead,
              backgroundColor: colorScheme.primary,
              icon: const Icon(Icons.done_all, color: Colors.white),
              label: const Text(
                'Tout marquer comme lu',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildHeader(BuildContext context, ThemeData theme, int unreadCount) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bouton retour et titre
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              Text(
                'Notifications',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Roboto-Bold',
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(
                width: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: Colors.white,
                      ),
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Text(
                            unreadCount > 9 ? '9+' : unreadCount.toString(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Statistiques
          Row(
            children: [
              _buildStatItem(
                context,
                'Non lues',
                unreadCount.toString(),
                Colors.white,
              ),
              const SizedBox(width: 20),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 28,
            fontWeight: FontWeight.w800,
            fontFamily: 'Roboto-Bold',
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: color.withOpacity(0.9),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(BuildContext context, ThemeData theme, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.withOpacity(0.1), width: 1),
        ),
      ),
      child: Row(
        children: _filterOptions.asMap().entries.map((entry) {
          final index = entry.key;
          final option = entry.value;
          final isSelected = _selectedFilter == index;

          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index < _filterOptions.length - 1 ? 8 : 0,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() => _selectedFilter = index);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : isDarkMode
                          ? const Color(0xFF2D2D2D)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected
                          ? Border.all(
                              color: theme.colorScheme.primary.withOpacity(0.3),
                              width: 1,
                            )
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        option,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : isDarkMode
                              ? Colors.white
                              : Colors.grey.shade800,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    dynamic notification,
    ThemeData theme,
    bool isDarkMode,
    Size size,
    bool isLast,
  ) {
    final isUnread = notification.readAt == '';
    final hasImage =
        notification.data['image'] != null &&
        notification.data['image'].isNotEmpty;
    final imageUrl = hasImage
        ? 'https://manager.robus.africa/public/${notification.data['image']}'
        : null;

    return Container(
      margin: EdgeInsets.fromLTRB(20, 8, 20, isLast ? 8 : 0),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => update(notification.id),
          onLongPress: () {
            // Option de menu contextuel pourrait être ajoutée ici
          },
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                if (!isDarkMode)
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
              ],
              border: Border.all(
                color: isUnread
                    ? theme.colorScheme.primary.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.1),
                width: isUnread ? 1.5 : 1,
              ),
            ),
            child: Stack(
              children: [
                // Indicateur non lu
                if (isUnread)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En-tête avec titre et date
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification.data['title'] ?? 'Notification',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isUnread
                                  ? theme.colorScheme.primary
                                  : isDarkMode
                                  ? Colors.white
                                  : Colors.grey.shade900,
                              overflow: TextOverflow.ellipsis,
                              fontFamily: 'Roboto-Bold',
                            ),
                            maxLines: 2,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          convert(notification.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: isDarkMode
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Message
                    Text(
                      notification.data['message'] ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDarkMode
                            ? Colors.grey.shade300
                            : Colors.grey.shade800,
                        height: 1.5,
                      ),
                    ),

                    if (hasImage) ...[
                      const SizedBox(height: 12),

                      Container(
                        width: 350,
                        height: 100,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            imageUrl!,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: Colors.white.withOpacity(0.2),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.5,
                                    valueColor: AlwaysStoppedAnimation(
                                      Colors.white.withOpacity(0.7),
                                    ),
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.white.withOpacity(0.1),
                                child: Center(
                                  child: Icon(
                                    Icons.image,
                                    color: Colors.white.withOpacity(0.5),
                                    size: 30,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],

                    // Indicateur lu/non lu
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isUnread
                                ? theme.colorScheme.primary.withOpacity(0.1)
                                : Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isUnread ? 'Nouveau' : 'Lu',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isUnread
                                  ? theme.colorScheme.primary
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ),

                        Icon(
                          isUnread
                              ? Icons.mark_email_unread_rounded
                              : Icons.mark_email_read_rounded,
                          color: isUnread
                              ? theme.colorScheme.primary
                              : Colors.grey.shade500,
                          size: 16,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    ThemeData theme,
    bool isDarkMode,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _selectedFilter == 1
                    ? Icons.notifications_off_rounded
                    : _selectedFilter == 2
                    ? Icons.notifications_none_rounded
                    : Icons.notifications_active_rounded,
                size: 60,
                color: theme.colorScheme.primary.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              _getEmptyStateTitle(),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: isDarkMode ? Colors.white : Colors.grey.shade900,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                _getEmptyStateDescription(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: isDarkMode
                      ? Colors.grey.shade400
                      : Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (_selectedFilter == 0)
              ElevatedButton(
                onPressed: () {
                  // Action pour rafraîchir
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Rafraîchir',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getEmptyStateTitle() {
    switch (_selectedFilter) {
      case 1:
        return 'Aucune notification non lue';
      case 2:
        return 'Aucune notification lue';
      default:
        return 'Aucune notification';
    }
  }

  String _getEmptyStateDescription() {
    switch (_selectedFilter) {
      case 1:
        return 'Vous n\'avez aucune notification non lue. Toutes vos notifications sont marquées comme lues.';
      case 2:
        return 'Vous n\'avez pas encore de notifications lues. Les notifications apparaîtront ici une fois que vous les aurez lues.';
      default:
        return 'Vous n\'avez pas encore reçu de notifications. Les notifications apparaîtront ici lorsqu\'elles seront disponibles.';
    }
  }
}
