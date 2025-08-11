import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../src/presentation/bloc/card/card_cubit.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _countryCodeController = TextEditingController();

  @override
  void dispose() {
    _countryCodeController.dispose();
    super.dispose();
  }

  void _addBannedCountry() {
    showCountryPicker(
      context: context,
      showPhoneCode: false,
      onSelect: (Country country) {
        final cubit = context.read<CardCubit>();
        final currentBanned = List<String>.from(cubit.state.bannedCountries);
        if (!currentBanned.contains(country.countryCode)) {
          currentBanned.add(country.countryCode);
          cubit.updateBannedCountries(currentBanned);
        }
      },
    );
  }

  void _removeBannedCountry(String countryCode) {
    final cubit = context.read<CardCubit>();
    final currentBanned = List<String>.from(cubit.state.bannedCountries);
    currentBanned.remove(countryCode);
    cubit.updateBannedCountries(currentBanned);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.check),
            tooltip: 'Done',
          ),
        ],
      ),
      body: BlocBuilder<CardCubit, CardState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Session Mode',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Session-only mode: Cards are only stored for the current session and not persisted to storage.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          Switch(
                            value: state.sessionOnlyMode,
                            onChanged: (value) {
                              context.read<CardCubit>().toggleSessionOnlyMode(value);
                            },
                          ),
                        ],
                      ),
                      if (state.sessionOnlyMode) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Current session cards: ${state.saved.length}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (state.saved.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: () {
                              context.read<CardCubit>().clearSession();
                            },
                            child: const Text('Clear Session'),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Banned Countries',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          IconButton(
                            onPressed: _addBannedCountry,
                            icon: const Icon(Icons.add),
                            tooltip: 'Add banned country',
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Cards from these countries will be rejected:',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      if (state.bannedCountries.isEmpty)
                        const Text(
                          'No countries banned',
                          style: TextStyle(fontStyle: FontStyle.italic),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: state.bannedCountries.map((code) {
                            return Chip(
                              label: Text(code),
                              onDeleted: () => _removeBannedCountry(code),
                              deleteIcon: const Icon(Icons.close, size: 18),
                            );
                          }).toList(),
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
}
