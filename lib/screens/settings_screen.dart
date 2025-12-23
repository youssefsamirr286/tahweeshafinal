// lib/screens/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/auth_cubit.dart';
import '../utils/app_colors.dart';
import '../utils/app_localizations.dart';
import 'customize_strategy_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showLanguageDialog(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final loc = AppLocalizations.of(context)!;
    
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(loc.translate('language')),
        backgroundColor: AppColors.cardDark,
        children: [
          SimpleDialogOption(
            onPressed: () {
              cubit.setLanguage('en');
              Navigator.pop(context);
            },
            child: const Text('English', style: TextStyle(fontSize: 16)),
          ),
          SimpleDialogOption(
            onPressed: () {
              cubit.setLanguage('ar');
              Navigator.pop(context);
            },
            child: const Text('العربية (Arabic)', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  void _showCurrencyDialog(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final loc = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) {
        return BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) {
            return AlertDialog(
              title: Text(loc.translate('currency')),
              backgroundColor: AppColors.cardDark,
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    title: Text(loc.translate('egp')),
                    value: 'EGP',
                    groupValue: state.currency,
                    onChanged: (val) {
                      if (val != null) cubit.setCurrency(val);
                      Navigator.pop(context);
                    },
                    activeColor: AppColors.primary,
                  ),
                  RadioListTile<String>(
                    title: Text(loc.translate('usd')),
                    value: 'USD',
                    groupValue: state.currency,
                    onChanged: (val) {
                      if (val != null) cubit.setCurrency(val);
                      Navigator.pop(context);
                    },
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final settingsCubit = context.watch<SettingsCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('settings')),
      ),
      body: ListView(
        children: [
          _buildSettingsTile(
            context,
            icon: Icons.language,
            title: loc.translate('language'),
            subtitle: settingsCubit.state.locale.languageCode == 'en' ? 'English' : 'العربية',
            onTap: () => _showLanguageDialog(context),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.auto_fix_high,
            title: 'Customize Strategy', // Consider localizing this too
            subtitle: 'choose your strategy',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CustomizeStrategyScreen()),
              );
            },
          ),
          _buildSettingsTile(
            context,
            icon: Icons.currency_exchange,
            title: loc.translate('currency'),
            subtitle: settingsCubit.state.currency,
            onTap: () => _showCurrencyDialog(context),
          ),
          const SizedBox(height: 24),
          // Log Out Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await context.read<AuthCubit>().logout();
                  if (context.mounted) {
                    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                  }
                },
                icon: const Icon(Icons.logout, color: Colors.white),
                label: Text(
                  loc.translate('logout'),
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF1744), // Neon Red
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSettingsTile(BuildContext context, {required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: Text(subtitle, style: const TextStyle(color: AppColors.textSecondary)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}