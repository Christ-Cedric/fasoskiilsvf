import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/chat/presentation/bloc/conversations_cubit.dart';
import '../../features/notifications/presentation/bloc/notifications_cubit.dart';
import 'ui_kit.dart';

/// Breakpoint separating mobile (untouched) and desktop/web fullscreen layouts.
const double kClientDesktopBreakpoint = 900.0;

bool isClientDesktop(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kClientDesktopBreakpoint;

/// Identifies which sidebar item should be highlighted on desktop.
enum ClientNavSection {
  home,
  explore,
  requests,
  discussions,
  notifications,
  profile,
}

/// Shared desktop shell (left sidebar + top bar) for the client space.
/// Mobile (`width < 900`) never uses this widget.
class ClientDesktopScaffold extends StatelessWidget {
  final ClientNavSection activeSection;
  final String title;
  final String? subtitle;
  final Widget body;
  final List<Widget>? headerActions;
  final bool showBackButton;

  const ClientDesktopScaffold({
    super.key,
    required this.activeSection,
    required this.title,
    required this.body,
    this.subtitle,
    this.headerActions,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final user = auth is Authenticated ? auth.user : null;
    final unreadMessages =
        context.select<ConversationsCubit, int>((c) => c.state.totalUnread);
    final unreadNotifications =
        context.select<NotificationsCubit, int>((c) => c.state.unreadCount);

    final formattedDate =
        DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(DateTime.now());
    final dateLabel = formattedDate.isEmpty
        ? ''
        : formattedDate[0].toUpperCase() + formattedDate.substring(1);

    return Scaffold(
      backgroundColor: Palette.background,
      body: Row(
        children: [
          _DesktopSidebar(
            activeSection: activeSection,
            unreadMessages: unreadMessages,
            unreadNotifications: unreadNotifications,
          ),
          Expanded(
            child: Column(
              children: [
                _DesktopTopBar(
                  title: title,
                  subtitle: subtitle ?? dateLabel,
                  showBackButton: showBackButton,
                  userName: user?.fullName ?? 'Client',
                  userEmail: user?.email ?? '',
                  userAvatar: user?.profilePicture,
                  unreadNotifications: unreadNotifications,
                  extraActions: headerActions,
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Wraps standalone client routes (`/artisans`, `/requests/:id`, etc.) in the
/// desktop shell when on desktop and logged in as a client; returns [mobileChild]
/// untouched on mobile or for non-client roles.
class ClientDesktopPage extends StatelessWidget {
  final ClientNavSection activeSection;
  final String title;
  final String? subtitle;
  final List<Widget>? headerActions;
  final bool showBackButton;
  final Widget desktopBody;
  final Widget mobileChild;

  const ClientDesktopPage({
    super.key,
    required this.activeSection,
    required this.title,
    required this.desktopBody,
    required this.mobileChild,
    this.subtitle,
    this.headerActions,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final isClient = auth is Authenticated && auth.user.isClient;
    if (!isClient || !isClientDesktop(context)) {
      return mobileChild;
    }
    return ClientDesktopScaffold(
      activeSection: activeSection,
      title: title,
      subtitle: subtitle,
      headerActions: headerActions,
      showBackButton: showBackButton,
      body: desktopBody,
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  final ClientNavSection activeSection;
  final int unreadMessages;
  final int unreadNotifications;

  const _DesktopSidebar({
    required this.activeSection,
    required this.unreadMessages,
    required this.unreadNotifications,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 248,
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(right: BorderSide(color: Palette.border)),
        boxShadow: [
          BoxShadow(
            color: Palette.ink.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 20, 20),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.go('/home'),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Palette.primaryDark, Palette.primary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.handyman_rounded,
                        color: Colors.white, size: 21),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FasoSkills',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: Palette.ink,
                            letterSpacing: -0.4,
                          ),
                        ),
                        Text(
                          'Espace Client',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Palette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SidebarGroupLabel('MENU'),
                  _SidebarItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: 'Accueil',
                    selected: activeSection == ClientNavSection.home,
                    onTap: () => context.go('/home'),
                  ),
                  _SidebarItem(
                    icon: Icons.explore_outlined,
                    activeIcon: Icons.explore_rounded,
                    label: 'Explorer',
                    selected: activeSection == ClientNavSection.explore,
                    onTap: () => context.go('/artisans'),
                  ),
                  _SidebarItem(
                    icon: Icons.assignment_outlined,
                    activeIcon: Icons.assignment_rounded,
                    label: 'Mes demandes',
                    selected: activeSection == ClientNavSection.requests,
                    onTap: () => context.go('/requests'),
                  ),
                  _SidebarItem(
                    icon: Icons.forum_outlined,
                    activeIcon: Icons.forum_rounded,
                    label: 'Discussions',
                    badge: unreadMessages,
                    selected: activeSection == ClientNavSection.discussions,
                    onTap: () => context.go('/discussions'),
                  ),
                  const SizedBox(height: 18),
                  const _SidebarGroupLabel('OUTILS'),
                  _SidebarItem(
                    icon: Icons.notifications_none_rounded,
                    activeIcon: Icons.notifications_rounded,
                    label: 'Notifications',
                    badge: unreadNotifications,
                    selected: activeSection == ClientNavSection.notifications,
                    onTap: () => context.go('/notifications'),
                  ),
                  _SidebarItem(
                    icon: Icons.person_outline_rounded,
                    activeIcon: Icons.person_rounded,
                    label: 'Profil & Paramètres',
                    selected: activeSection == ClientNavSection.profile,
                    onTap: () => context.go('/profile'),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: Palette.heroGradient,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Palette.primary.withValues(alpha: 0.22),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.add_task_rounded,
                        color: Colors.white, size: 18),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Nouvelle demande',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Recevez des devis d’artisans qualifiés.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => context.push('/request-quote'),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Créer'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Palette.primaryDark,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        textStyle: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarGroupLabel extends StatelessWidget {
  final String text;
  const _SidebarGroupLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Palette.faint,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badge;
  final bool selected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? Palette.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: selected
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Palette.primary.withValues(alpha: 0.24),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  )
                : null,
            child: Row(
              children: [
                Icon(
                  selected ? activeIcon : icon,
                  size: 20,
                  color: selected ? Colors.white : Palette.muted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: selected ? Colors.white : Palette.text,
                    ),
                  ),
                ),
                if (badge > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: selected
                          ? Colors.white.withValues(alpha: 0.24)
                          : Palette.primarySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badge > 99 ? '99+' : '$badge',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: selected ? Colors.white : Palette.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopTopBar extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showBackButton;
  final String userName;
  final String userEmail;
  final String? userAvatar;
  final int unreadNotifications;
  final List<Widget>? extraActions;

  const _DesktopTopBar({
    required this.title,
    required this.subtitle,
    required this.showBackButton,
    required this.userName,
    required this.userEmail,
    required this.userAvatar,
    required this.unreadNotifications,
    this.extraActions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: Palette.background,
        border: Border(bottom: BorderSide(color: Palette.border)),
      ),
      child: Row(
        children: [
          if (showBackButton && context.canPop()) ...[
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => context.pop(),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Palette.border),
                  ),
                  child: const Icon(Icons.arrow_back_rounded,
                      size: 18, color: Palette.ink),
                ),
              ),
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: Palette.ink,
                    letterSpacing: -0.4,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Palette.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          if (extraActions != null) ...[
            ...extraActions!,
            const SizedBox(width: 12),
          ],
          _TopIconButton(
            tooltip: 'Explorer les artisans',
            icon: Icons.search_rounded,
            onTap: () => context.push('/artisans'),
          ),
          const SizedBox(width: 10),
          _TopIconButton(
            tooltip: 'Notifications',
            icon: Icons.notifications_none_rounded,
            badge: unreadNotifications,
            onTap: () => context.push('/notifications'),
          ),
          const SizedBox(width: 14),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => context.go('/profile'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Palette.border),
              ),
              child: Row(
                children: [
                  Avatar(
                    name: userName,
                    imageUrl: userAvatar,
                    size: 34,
                  ),
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 150),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Palette.ink,
                          ),
                        ),
                        const Text(
                          'Client',
                          style: TextStyle(
                            fontSize: 11,
                            color: Palette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final int badge;

  const _TopIconButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Palette.border),
            ),
            alignment: Alignment.center,
            child: CountBadge(
              count: badge,
              child: Icon(icon, size: 20, color: Palette.ink),
            ),
          ),
        ),
      ),
    );
  }
}
