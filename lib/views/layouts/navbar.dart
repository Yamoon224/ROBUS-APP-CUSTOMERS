import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_web_browser/flutter_web_browser.dart';
import 'package:provider/provider.dart';
import 'package:robus/config.dart';
import 'package:robus/constant.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/views/notification.dart';
import '../../providers/combine.dart';

class NavBar extends StatefulWidget implements PreferredSizeWidget {
  final bool back;
  final String? customTitle;
  final bool showActions;
  final VoidCallback? onBackPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double elevation;
  final double borderRadius; // Nouveau paramètre pour le border radius
  
  const NavBar({
    Key? key, 
    required this.back,
    this.customTitle,
    this.showActions = true,
    this.onBackPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation = 1,
    this.borderRadius = 20, // Valeur par défaut
  }) : super(key: key);

  @override
  State<NavBar> createState() => _NavBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 8);
}

class _NavBarState extends State<NavBar> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _isHoveringWhatsapp = false;
  bool _isHoveringNotification = false;
  int _lastUnreadCount = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final combineProvider = Provider.of<CombineProvider>(context);
    final notifications = combineProvider.notifications;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDarkMode = theme.brightness == Brightness.dark;
    
    final unreadCount = notifications.isNotEmpty 
        ? notifications.where((e) => e.readAt == '' || e.readAt == null).length 
        : 0;
    
    if (unreadCount > _lastUnreadCount && _lastUnreadCount > 0) {
      _triggerNotificationAnimation();
    }
    _lastUnreadCount = unreadCount;

    // Couleurs
    final bgColor = widget.backgroundColor ?? (isDarkMode ? colorScheme.surface : Colors.white);
    final fgColor = widget.foregroundColor ?? (isDarkMode ? colorScheme.onSurface : Colors.black);

    return Container(
      // decoration: BoxDecoration(
      //   boxShadow: [
      //     BoxShadow(
      //       color: Colors.black.withOpacity(0.05),
      //       blurRadius: 16,
      //       offset: const Offset(0, 4),
      //       spreadRadius: 0,
      //     ),
      //   ],
      // ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius), 
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            border: Border(
              bottom: BorderSide(
                color: isDarkMode 
                  ? Colors.grey.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.08),
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  
                  widget.back
                      ? _buildBackButton(fgColor)
                      : _buildMenuButton(fgColor),
                  
                  const Spacer(),
                  
                  // Titre
                  // _buildTitle(fgColor),
                  
                  const Spacer(),
                  
                  // Actions
                  if (widget.showActions) 
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Bouton WhatsApp
                        _buildWhatsAppButton(fgColor),
                        
                        const SizedBox(width: 8),
                        
                        // Bouton Notifications
                        _buildNotificationButton(unreadCount, fgColor, colorScheme),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton(Color fgColor) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fgColor.withOpacity(0.05),
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: widget.onBackPressed ?? () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(22),
          splashColor: fgColor.withOpacity(0.1),
          highlightColor: fgColor.withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: _buildColoredSvg(
              '${CommonVariable.svgPath}back.svg',
              color: fgColor.withOpacity(0.8),
              width: 20,
              height: 20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(Color fgColor) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fgColor.withOpacity(0.05),
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: () => Scaffold.of(context).openDrawer(),
          borderRadius: BorderRadius.circular(22),
          splashColor: fgColor.withOpacity(0.1),
          highlightColor: fgColor.withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: _buildColoredSvg(
              '${CommonVariable.svgPath}menu.svg',
              color: fgColor.withOpacity(0.8),
              width: 20,
              height: 20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(Color fgColor) {
    return Flexible(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          widget.customTitle ?? appTitle,
          style: TextStyle(
            color: fgColor,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            height: 1.2,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildWhatsAppButton(Color fgColor) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHoveringWhatsapp = true),
      onExit: (_) => setState(() => _isHoveringWhatsapp = false),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _isHoveringWhatsapp 
              ? const Color(0xFF25D366).withOpacity(0.1)
              : fgColor.withOpacity(0.05),
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: _openWhatsApp,
            borderRadius: BorderRadius.circular(22),
            splashColor: const Color(0xFF25D366).withOpacity(0.2),
            highlightColor: const Color(0xFF25D366).withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Image.asset(
                '${CommonVariable.imgRoute}whatsapp.png',
                width: 22,
                height: 22,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationButton(int unreadCount, Color fgColor, ColorScheme colorScheme) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHoveringNotification = true),
      onExit: (_) => setState(() => _isHoveringNotification = false),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _isHoveringNotification 
              ? colorScheme.primary.withOpacity(0.1)
              : fgColor.withOpacity(0.05),
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: () => Helper.nextPage(context, const NotificationPage()),
            borderRadius: BorderRadius.circular(22),
            splashColor: colorScheme.primary.withOpacity(0.2),
            highlightColor: colorScheme.primary.withOpacity(0.1),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Icône de notification
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: _buildColoredSvg(
                    '${CommonVariable.svgPath}bell.svg',
                    color: fgColor.withOpacity(0.8),
                    width: 20,
                    height: 20,
                  ),
                ),
                
                // Badge de notification
                if (unreadCount > 0)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: _buildNotificationBadge(unreadCount, colorScheme),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationBadge(int count, ColorScheme colorScheme) {
    return Container(
      width: count > 9 ? 22 : 20,
      height: count > 9 ? 22 : 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorScheme.error,
        border: Border.all(
          color: Colors.white,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.error.withOpacity(0.4),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          count > 9 ? '9+' : count.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            height: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildColoredSvg(String path, {Color? color, double? width, double? height}) {
    try {
      return SvgPicture.asset(
        path,
        width: width,
        height: height,
        color: color ,
        fit: BoxFit.contain,
      );
    } catch (e) {
      debugPrint('Error loading SVG: $e');
      return Icon(
        Icons.error_outline,
        color: color,
        size: width,
      );
    }
  }

  void _triggerNotificationAnimation() {
    // Animation simple pour les nouvelles notifications
    _pulseController.forward(from: 0);
  }

  void _openWhatsApp() async {
    try {
      final url = "https://api.whatsapp.com/send?phone=$whatsApp&text=${Uri.encodeComponent('$appTitle j\'ai une préoccupation')}";
      
      await FlutterWebBrowser.openWebPage(
        url: url,
        customTabsOptions: const CustomTabsOptions(
          colorScheme: CustomTabsColorScheme.dark,
          shareState: CustomTabsShareState.on,
          instantAppsEnabled: true,
          showTitle: true,
          urlBarHidingEnabled: true,
        ),
        safariVCOptions: const SafariViewControllerOptions(
          barCollapsingEnabled: true,
          preferredBarTintColor: Color(0xFF25D366),
          preferredControlTintColor: Colors.white,
          dismissButtonStyle: SafariViewControllerDismissButtonStyle.close,
          modalPresentationCapturesStatusBarAppearance: true,
        ),
      );
    } catch (e) {
      debugPrint('Error opening WhatsApp: $e');
      // Fallback option
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Impossible d\'ouvrir WhatsApp'),
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }
}