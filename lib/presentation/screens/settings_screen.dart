import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/settings/settings_bloc.dart';
import '../blocs/settings/settings_event.dart';
import '../blocs/settings/settings_state.dart';
import '../../core/theme/app_theme.dart';
import '../../../domain/entities/ai_provider_entity.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  AIProviderEntity? _selectedProviderForEdit;
  late TextEditingController _nameController;
  late TextEditingController _baseUrlController;
  late TextEditingController _apiKeyController;
  late TextEditingController _modelController;
  bool _obscureApiKey = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _baseUrlController = TextEditingController();
    _apiKeyController = TextEditingController();
    _modelController = TextEditingController();

    // Reset connection test results when settings screen is opened
    context.read<SettingsBloc>().add(ResetTestResult());

    final state = context.read<SettingsBloc>().state;
    if (state.providers.isNotEmpty) {
      // Edit the active provider by default
      _selectedProviderForEdit = state.activeProvider ?? state.providers.first;
      _populateFields(_selectedProviderForEdit!);
    }
  }

  void _populateFields(AIProviderEntity provider) {
    _nameController.text = provider.name;
    _baseUrlController.text = provider.baseUrl;
    _apiKeyController.text = provider.apiKey;
    _modelController.text = provider.model;
    context.read<SettingsBloc>().add(ResetTestResult());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _baseUrlController.dispose();
    _apiKeyController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  void _saveSettings() {
    if (_selectedProviderForEdit != null) {
      final updatedProvider = _selectedProviderForEdit!.copyWith(
        name: _nameController.text.trim(),
        baseUrl: _baseUrlController.text.trim(),
        apiKey: _apiKeyController.text.trim(),
        model: _modelController.text.trim(),
      );
      context.read<SettingsBloc>().add(SaveProviderConfig(updatedProvider));
      setState(() {
        _selectedProviderForEdit = updatedProvider;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${updatedProvider.name} settings saved successfully'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _testConnection() {
    if (_selectedProviderForEdit != null) {
      final temporaryProvider = _selectedProviderForEdit!.copyWith(
        name: _nameController.text.trim(),
        baseUrl: _baseUrlController.text.trim(),
        apiKey: _apiKeyController.text.trim(),
        model: _modelController.text.trim(),
      );
      context.read<SettingsBloc>().add(TestProvider(temporaryProvider));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: BlocConsumer<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state.testConnectionResult != null) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.testConnectionResult!
                      ? 'Connection Successful!'
                      : 'Connection Failed. Check API Key or endpoint.',
                ),
                backgroundColor: state.testConnectionResult!
                    ? Colors.green
                    : Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.providers.isEmpty) {
            return const Center(child: Text('No providers configured.'));
          }

          // Fallback if null
          _selectedProviderForEdit ??=
              state.activeProvider ?? state.providers.first;

          final isDark = Theme.of(context).brightness == Brightness.dark;

          return ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              // 1. Theme Configuration
              _buildSectionTitle(context, 'Appearance'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 12.0,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E1E20)
                              : const Color(0xFFF4F4F5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.dark_mode_outlined,
                          color: isDark ? Colors.white70 : Colors.black87,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dark Theme Mode',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Switch the app to a dark color system',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value:
                            state.themeMode == ThemeMode.dark ||
                            (state.themeMode == ThemeMode.system &&
                                MediaQuery.of(context).platformBrightness ==
                                    Brightness.dark),
                        onChanged: (bool value) {
                          context.read<SettingsBloc>().add(
                            UpdateThemeMode(
                              value ? ThemeMode.dark : ThemeMode.light,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 2. Active Provider Toggle
              _buildSectionTitle(context, 'Active AI Model Provider'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: state.providers.map((provider) {
                      final isSelected =
                          state.activeProvider?.id == provider.id;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected
                                  ? (isDark ? Colors.white54 : Colors.black54)
                                  : Colors.transparent,
                              width: 1.0,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 4.0,
                            ),
                            title: Text(
                              provider.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            subtitle: Text(
                              provider.model,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppTheme.textSecondaryDark
                                    : AppTheme.textSecondaryLight,
                              ),
                            ),
                            trailing: isSelected
                                ? Icon(
                                    Icons.check_circle_rounded,
                                    color: isDark ? Colors.white : Colors.black,
                                  )
                                : Icon(
                                    Icons.circle_outlined,
                                    color: isDark
                                        ? AppTheme.borderDark
                                        : AppTheme.borderLight,
                                  ),
                            onTap: () {
                              context.read<SettingsBloc>().add(
                                SelectProvider(provider.id),
                              );
                              // Also update editing fields to the selected provider
                              setState(() {
                                _selectedProviderForEdit = provider;
                                _populateFields(provider);
                              });
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 3. Provider Details Form Configuration
              _buildSectionTitle(context, 'Configure Connection'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Select Provider to configure
                      DropdownButtonFormField<String>(
                        key: ValueKey(_selectedProviderForEdit?.id),
                        initialValue: _selectedProviderForEdit?.id,
                        decoration: const InputDecoration(
                          labelText: 'Select Provider to Edit',
                        ),
                        items: state.providers.map((p) {
                          return DropdownMenuItem<String>(
                            value: p.id,
                            child: Text(p.name),
                          );
                        }).toList(),
                        onChanged: (String? value) {
                          if (value != null) {
                            setState(() {
                              _selectedProviderForEdit = state.providers
                                  .firstWhere((p) => p.id == value);
                              _populateFields(_selectedProviderForEdit!);
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Provider Name
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Provider Name',
                          hintText: 'e.g. OpenAI, Anthropic, Custom...',
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Base URL
                      TextField(
                        controller: _baseUrlController,
                        decoration: const InputDecoration(
                          labelText: 'Base Endpoint URL',
                          hintText: 'https://...',
                        ),
                      ),
                      const SizedBox(height: 16),

                      // API Key Field (securely toggleable visibility)
                      TextField(
                        controller: _apiKeyController,
                        obscureText: _obscureApiKey,
                        decoration: InputDecoration(
                          labelText: 'API Secret Key',
                          hintText: 'Enter API Key (persisted locally)',
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureApiKey
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureApiKey = !_obscureApiKey;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Model Name
                      TextField(
                        controller: _modelController,
                        decoration: const InputDecoration(
                          labelText: 'AI Model Identifier',
                          hintText: 'e.g. gpt-4o-mini',
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: state.isTestingConnection
                                  ? null
                                  : _testConnection,
                              icon: state.isTestingConnection
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      state.testConnectionResult == true
                                          ? Icons.check_circle
                                          : (state.testConnectionResult == false
                                                ? Icons.error
                                                : Icons.bolt),
                                      color: state.testConnectionResult == true
                                          ? Colors.green
                                          : (state.testConnectionResult == false
                                                ? Colors.red
                                                : null),
                                      size: 16,
                                    ),
                              label: const Text('Test Connection'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: isDark
                                    ? Colors.white
                                    : Colors.black,
                                side: BorderSide(
                                  color: isDark
                                      ? AppTheme.borderDark
                                      : AppTheme.borderLight,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: _saveSettings,
                              style: FilledButton.styleFrom(
                                backgroundColor: isDark
                                    ? Colors.white
                                    : Colors.black,
                                foregroundColor: isDark
                                    ? Colors.black
                                    : Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text('Save Config'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: isDark
              ? AppTheme.textSecondaryDark
              : AppTheme.textSecondaryLight,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
