import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled/core/config/app_config.dart';
import 'package:untitled/viewmodels/settings_viewmodel.dart';
import 'package:untitled/viewmodels/recipe_viewmodel.dart';
import 'package:untitled/widgets/heritage_patterns.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _idController;
  late TextEditingController _apiKeyController;
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final settings = Provider.of<SettingsViewModel>(context, listen: false);
    _idController = TextEditingController(text: settings.spreadsheetId);
    _apiKeyController = TextEditingController(text: settings.apiKey);
    _nameController = TextEditingController(text: settings.sheetName);
  }

  @override
  void dispose() {
    _idController.dispose();
    _apiKeyController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _saveSheetConfig() async {
    if (_formKey.currentState!.validate()) {
      final settings = Provider.of<SettingsViewModel>(context, listen: false);
      final recipeVm = Provider.of<RecipeViewModel>(context, listen: false);

      await settings.updateSheetConfig(
        _idController.text,
        _apiKeyController.text,
        _nameController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Google Sheets connection settings updated successfully!')),
        );
        // Force refresh recipes from the new sheet source
        recipeVm.loadRecipes(forceRefresh: true);
      }
    }
  }

  void _resetSheetConfig() async {
    final settings = Provider.of<SettingsViewModel>(context, listen: false);
    final recipeVm = Provider.of<RecipeViewModel>(context, listen: false);

    await settings.resetSheetConfig();

    _idController.text = AppConfig.defaultSpreadsheetId;
    _apiKeyController.text = AppConfig.defaultApiKey;
    _nameController.text = AppConfig.defaultSheetName;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Restored default Google Sheets database.')),
      );
      recipeVm.loadRecipes(forceRefresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = Provider.of<SettingsViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Theme Mode Customizer
            Text('Aesthetics & Theme', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    title: const Text('Light Theme (Coconut Cream)'),
                    value: ThemeMode.light,
                    groupValue: settings.themeMode,
                    activeColor: theme.colorScheme.primary,
                    onChanged: (mode) => settings.setThemeMode(mode!),
                  ),
                  RadioListTile<ThemeMode>(
                    title: const Text('Dark Theme (Charcoal)'),
                    value: ThemeMode.dark,
                    groupValue: settings.themeMode,
                    activeColor: theme.colorScheme.primary,
                    onChanged: (mode) => settings.setThemeMode(mode!),
                  ),
                  RadioListTile<ThemeMode>(
                    title: const Text('System Default'),
                    value: ThemeMode.system,
                    groupValue: settings.themeMode,
                    activeColor: theme.colorScheme.primary,
                    onChanged: (mode) => settings.setThemeMode(mode!),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Google Sheets database Configuration Panel
            Text('Google Sheets Integration', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TraditionalBorderContainer(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Customize your recipe database source by inputting your public Google Sheet details.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _idController,
                      decoration: const InputDecoration(
                        labelText: 'Spreadsheet ID',
                        border: OutlineInputBorder(),
                        hintText: 'e.g. 13hP3fBw9m6D9C...',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Spreadsheet ID cannot be empty';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _apiKeyController,
                      decoration: const InputDecoration(
                        labelText: 'API Key (Optional)',
                        border: OutlineInputBorder(),
                        hintText: 'Leave empty if sheet is public',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Sheet Name / Range',
                        border: OutlineInputBorder(),
                        hintText: 'e.g. Recipes',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Sheet name cannot be empty';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _resetSheetConfig,
                            child: const Text('Reset Defaults'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _saveSheetConfig,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.primary,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Save & Sync'),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // About Malaysia / Info
            Text('About & Info', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.flag_outlined),
                    title: const Text('About Malaysian Food Heritage'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showAboutMalaysiaDialog(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('About Application'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showAboutAppDialog(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Privacy Policy'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showPrivacyPolicyDialog(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showAboutMalaysiaDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Malaysian Food Culture'),
          content: const SingleChildScrollView(
            child: Text(
              'Malaysia is a cultural melting pot where Malay, Chinese, Indian, and indigenous culinary traditions blend. Traditional Malay cuisine is characterized by its aromatic use of fresh herbs, spices, and ingredients like coconut milk (santan), tamarind (asam), lemongrass (serai), and galangal (lengkuas).\n\nDishes are traditionally cooked slowly to develop rich flavors. This app serves as a digital cookbook celebrating these traditional practices, passing down authentic culinary heritage to generations to come.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            )
          ],
        );
      },
    );
  }

  void _showAboutAppDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Malay Heritage Recipes'),
          content: const SingleChildScrollView(
            child: Text(
              'Malay Heritage Recipes Malaysia\nVersion: 1.0.0\n\nThis application is designed to introduce and preserve traditional Malaysian heritage recipes. It connects dynamically to a Google Sheet database so recipes can be updated and expanded in real-time.\n\nDeveloped with Flutter and Material Design 3, providing premium animations, offline caching, and responsive design systems.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            )
          ],
        );
      },
    );
  }

  void _showPrivacyPolicyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Privacy Policy'),
          content: const SingleChildScrollView(
            child: Text(
              'Your privacy is important to us. This application does not collect, store, or share any personal identifying information.\n\nAny customized Google Sheets configuration (API Keys or Spreadsheet IDs) and favorited recipes are saved locally on your device via SharedPreferences and are never transmitted to external servers other than direct queries to the specified Google Sheets endpoint.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            )
          ],
        );
      },
    );
  }
}
