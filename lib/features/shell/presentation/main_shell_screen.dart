import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrava/core/router/app_router.dart';
import 'package:terrava/features/messaging/providers/conversations_provider.dart';
import 'package:terrava/features/shell/presentation/terrava_bottom_nav.dart';

@RoutePage()
class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadMessagesCountProvider);
    return AutoTabsRouter(
      routes: const [
        HomeRoute(),
        MapHomeRoute(),
        SavedRoute(),
        MessagesRoute(),
        ProfileRoute(),
      ],
      builder: (context, child) {
        final tabsRouter = AutoTabsRouter.of(context);
        return _ShellChrome(
          activeIndex: tabsRouter.activeIndex,
          messagesBadge: unread,
          onTap: tabsRouter.setActiveIndex,
          child: child,
        );
      },
    );
  }
}

class _ShellChrome extends StatefulWidget {
  const _ShellChrome({
    required this.activeIndex,
    required this.messagesBadge,
    required this.onTap,
    required this.child,
  });

  final int activeIndex;
  final int messagesBadge;
  final ValueChanged<int> onTap;
  final Widget child;

  @override
  State<_ShellChrome> createState() => _ShellChromeState();
}

class _ShellChromeState extends State<_ShellChrome> {
  var _homeScrolled = false;

  @override
  void didUpdateWidget(_ShellChrome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activeIndex != 0 && _homeScrolled) {
      _homeScrolled = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final onHome = widget.activeIndex == 0;
    final themeDark = Theme.of(context).brightness == Brightness.dark;
    final overHero = onHome && !_homeScrolled;
    final lightIcons = themeDark || overHero;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: lightIcons ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (!onHome || notification.metrics.axis != Axis.vertical) {
            return false;
          }
          if (notification.depth != 0) return false;
          final scrolled = notification.metrics.pixels > 48;
          if (scrolled != _homeScrolled) {
            setState(() => _homeScrolled = scrolled);
          }
          return false;
        },
        child: Scaffold(
          body: Stack(
            children: [
              widget.child,
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: TerravaBottomNav(
                  activeIndex: widget.activeIndex,
                  messagesBadge: widget.messagesBadge,
                  dark: themeDark,
                  onTap: widget.onTap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
