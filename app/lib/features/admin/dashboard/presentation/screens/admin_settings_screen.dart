import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/di/injection.dart';
import '../../domain/repositories/admin_extended_repository.dart';
import '../../../presentation/widgets/admin_shared_widgets.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _repository = getIt<AdminExtendedRepository>();
  bool _isLoading = true;
  bool _isSaving = false;

  final _platformNameCtrl = TextEditingController();
  final _supportEmailCtrl = TextEditingController();
  final _supportPhoneCtrl = TextEditingController();
  final _commissionCtrl = TextEditingController();
  bool _maintenanceMode = false;
  bool _registrationOpen = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    final res = await _repository.getSettings();
    if (mounted && res.isSuccess) {
      final data = res.dataOrNull ?? {};
      _platformNameCtrl.text =
          (data['platformName'] ?? 'FasoSkills').toString();
      _supportEmailCtrl.text =
          (data['supportEmail'] ?? 'contact@fasoskills.bf').toString();
      _supportPhoneCtrl.text =
          (data['supportPhone'] ?? '+226 70 00 00 00').toString();
      _commissionCtrl.text = (data['commissionRate'] ?? '0').toString();
      _maintenanceMode = data['maintenanceMode'] == true;
      _registrationOpen = data['registrationOpen'] != false;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    final res = await _repository.updateSettings({
      'platformName': _platformNameCtrl.text.trim(),
      'supportEmail': _supportEmailCtrl.text.trim(),
      'supportPhone': _supportPhoneCtrl.text.trim(),
      'commissionRate': double.tryParse(_commissionCtrl.text.trim()) ?? 0,
      'maintenanceMode': _maintenanceMode,
      'registrationOpen': _registrationOpen,
    });

    if (mounted) {
      setState(() => _isSaving = false);
      if (res.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Paramètres enregistrés avec succès'),
              backgroundColor: AppTheme.adminSuccess),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(res.failureOrNull?.message ?? 'Erreur'),
              backgroundColor: AppTheme.adminDanger),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminShellScaffold(
      currentIndex: 9, // Paramètres
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Configuration & Paramètres Plateforme',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.adminIndigo),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Gérez les options globales de FasoSkills',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.adminIndigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                  ),
                  icon: _isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.save_rounded, size: 18),
                  label: const Text('Enregistrer les modifications'),
                  onPressed: _isSaving ? null : _saveSettings,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.adminCardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Général',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _platformNameCtrl,
                              decoration: const InputDecoration(
                                  labelText: 'Nom de la plateforme',
                                  border: OutlineInputBorder()),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _supportEmailCtrl,
                                    decoration: const InputDecoration(
                                        labelText: 'Email de support',
                                        border: OutlineInputBorder()),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: TextField(
                                    controller: _supportPhoneCtrl,
                                    decoration: const InputDecoration(
                                        labelText: 'Téléphone de support',
                                        border: OutlineInputBorder()),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            const Divider(),
                            const SizedBox(height: 16),
                            const Text('Règles Métier & Sécurité',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _commissionCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Taux de commission plateforme (%)',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SwitchListTile(
                              title: const Text('Inscriptions ouvertes'),
                              subtitle: const Text(
                                  'Autoriser les nouveaux utilisateurs à créer un compte'),
                              value: _registrationOpen,
                              onChanged: (v) =>
                                  setState(() => _registrationOpen = v),
                            ),
                            SwitchListTile(
                              title: const Text('Mode maintenance'),
                              subtitle: const Text(
                                  'Bloque les accès clients/artisans temporairement'),
                              value: _maintenanceMode,
                              onChanged: (v) =>
                                  setState(() => _maintenanceMode = v),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
