import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/di/injection.dart';
import 'package:fasoskills_core/features/auth/domain/models/user.dart';
import 'package:fasoskills_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:fasoskills_core/features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/widgets/profile_photo_sheet.dart';
import 'ui_kit.dart';

/// Account settings shared by the client and artisan profiles.
class AccountSection extends StatelessWidget {
  final User user;
  const AccountSection({super.key, required this.user});

  Future<void> _editIdentity(BuildContext context) async {
    final name = TextEditingController(text: user.fullName);
    final phone = TextEditingController(text: user.phone ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mes informations',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Nom complet')),
          const SizedBox(height: 10),
          TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Téléphone')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Enregistrer')),
        ],
      ),
    );
    if (saved != true || !context.mounted) return;
    final result = await getIt<AuthRepository>()
        .updateProfile(fullName: name.text.trim(), phone: phone.text.trim());
    if (!context.mounted) return;
    result.when(
      success: (u) {
        context.read<AuthBloc>().add(UserUpdated(u));
        showFeedback(context, 'Profil mis à jour');
      },
      failure: (f) => showFeedback(context, f.message, error: true),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Palette.danger),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<AuthBloc>().add(LogoutRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Mon compte'),
        const SizedBox(height: 6),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(children: [
            _row(
                Icons.add_a_photo_outlined,
                'Photo de profil',
                user.profilePicture != null && user.profilePicture!.isNotEmpty
                    ? 'Modifier ou supprimer la photo'
                    : 'Ajouter une photo de profil',
                () => showProfilePhotoSheet(context, user)),
            const Divider(height: 1, indent: 52),
            _row(
                Icons.badge_outlined,
                'Mes informations',
                '${user.fullName}${(user.phone ?? '').isNotEmpty ? ' · ${user.phone}' : ''}',
                () => _editIdentity(context)),
            const Divider(height: 1, indent: 52),
            _row(
                Icons.lock_outline_rounded,
                'Mot de passe',
                'Modifier mon mot de passe',
                () => context.push('/change-password')),
            const Divider(height: 1, indent: 52),
            _row(Icons.logout_rounded, 'Se déconnecter', user.email,
                () => _logout(context),
                danger: true),
          ]),
        ),
      ],
    );
  }

  Widget _row(IconData icon, String title, String subtitle, VoidCallback onTap,
      {bool danger = false}) {
    final color = danger ? Palette.danger : Palette.ink;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          Icon(icon, color: danger ? Palette.danger : Palette.primary),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: TextStyle(fontWeight: FontWeight.w700, color: color)),
              Text(subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Palette.muted)),
            ]),
          ),
          const Icon(Icons.chevron_right_rounded, color: Palette.faint),
        ]),
      ),
    );
  }
}
