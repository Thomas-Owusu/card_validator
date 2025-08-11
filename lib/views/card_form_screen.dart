import 'package:card_scanner/card_scanner.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';

import '../src/presentation/bloc/card/card_cubit.dart';
import '../models/saved_card.dart';
import '../widgets/success_message.dart';
import '../widgets/card_list_item.dart';
import '../widgets/edit_card_dialog.dart';
import 'settings_screen.dart';

class CardFormScreen extends StatefulWidget {
  const CardFormScreen({super.key});

  @override
  State<CardFormScreen> createState() => _CardFormScreenState();
}

class _CardFormScreenState extends State<CardFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _numberCtrl = TextEditingController();
  final TextEditingController _cvvCtrl = TextEditingController();
  final TextEditingController _holderNameCtrl = TextEditingController();
  int? _selectedMonth;
  int? _selectedYear;
  String? _countryCode;
  bool _showSuccessMessage = false;
  final Logger _logger = Logger();

  @override
  void dispose() {
    _numberCtrl.dispose();
    _cvvCtrl.dispose();
    _holderNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    try {
      _logger.i('Starting card scan...');
      _logger.d('Mounted state: $mounted');
      
      _logger.d('Calling CardScanner.scanCard()...');
      final CardDetails? details = await CardScanner.scanCard();
      _logger.i('Scan completed. Details: $details');
      _logger.d('Details type: ${details.runtimeType}');
      _logger.d('Details is null: ${details == null}');
      
      if (!mounted) return;
      
      if (details != null) {
        _logger.i('Card Details received:');
        _logger.d('  Card Number: "${details.cardNumber}"');
        _logger.d('  Expiry Date: "${details.expiryDate}"');
        _logger.d('  Card Holder: "${details.cardHolderName}"');
        _logger.d('  Card Number length: ${details.cardNumber.length}');
        _logger.d('  Card Number isEmpty: ${details.cardNumber.isEmpty}');
        
        setState(() {
          if (details.cardNumber.isNotEmpty) {
            _numberCtrl.text = details.cardNumber.replaceAll(' ', '');
            _logger.i('Card number populated: ${_numberCtrl.text}');
          } else {
            _logger.w('Card number is empty, not populating');
          }
          
          if (details.cardHolderName.isNotEmpty) {
            _holderNameCtrl.text = details.cardHolderName;
            _logger.i('Cardholder name populated: ${_holderNameCtrl.text}');
          }
          
          if (details.expiryDate.isNotEmpty) {
            try {
              final parts = details.expiryDate.split('/');
              if (parts.length == 2) {
                final month = int.tryParse(parts[0]);
                final year = int.tryParse(parts[1]);
                
                if (month != null && month >= 1 && month <= 12) {
                  _selectedMonth = month;
                  _logger.i('Month populated: $_selectedMonth');
                }
                
                if (year != null) {
                  final currentYear = DateTime.now().year;
                  final fullYear = year < 50 ? 2000 + year : 1900 + year;
                  if (fullYear >= currentYear && fullYear <= currentYear + 20) {
                    _selectedYear = fullYear;
                    _logger.i('Year populated: $_selectedYear');
                  }
                }
              }
            } catch (e) {
              _logger.e('Failed to parse expiration date: ${details.expiryDate}', error: e);
            }
          }
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Card scanned successfully!'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        _logger.w('No card details returned from scanner');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No card details detected. Please try again.\n\nTips:\n• Ensure good lighting\n• Keep card steady and flat\n• Avoid glare and shadows\n• Make sure card is fully visible'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 6),
            ),
          );
        }
      }
    } catch (e) {
      _logger.e('Card scanning error: $e', error: e, stackTrace: StackTrace.current);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Scanning failed: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  void _editCard(SavedCard card) {
    showDialog(
      context: context,
      builder: (context) => EditCardDialog(
        card: card,
        onSave: (updatedCard) {
          context.read<CardCubit>().editCard(card, updatedCard);
        },
      ),
    );
  }

  void _deleteCard(SavedCard card) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Card'),
        content: Text('Are you sure you want to delete the card ending in ${card.number.substring(card.number.length - 4)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<CardCubit>().deleteCard(card.number);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _pickCountry() {
    showCountryPicker(
      context: context,
      showPhoneCode: false,
      onSelect: (Country c) => setState(() => _countryCode = c.countryCode),
    );
  }

  void _showMonthPicker() {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => Container(
        height: 320,
        padding: const EdgeInsets.only(top: 6.0),
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: CupertinoColors.separator),
                  ),
                  color: CupertinoColors.systemBackground.resolveFrom(context),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Select Month',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      color: CupertinoColors.activeBlue,
                      borderRadius: BorderRadius.circular(8),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Done',
                        style: TextStyle(
                          color: CupertinoColors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 40.0,
                  onSelectedItemChanged: (int index) {
                    setState(() {
                      _selectedMonth = index + 1;
                    });
                  },
                  scrollController: FixedExtentScrollController(
                    initialItem: (_selectedMonth ?? 1) - 1,
                  ),
                  children: List<Widget>.generate(12, (int index) {
                    final month = index + 1;
                    return Center(
                      child: Text(
                        month.toString().padLeft(2, '0'),
                        style: const TextStyle(fontSize: 18),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showYearPicker() {
    final currentYear = DateTime.now().year;
    final years = List.generate(20, (index) => currentYear + index);
    
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => Container(
        height: 320,
        padding: const EdgeInsets.only(top: 6.0),
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: CupertinoColors.separator),
                  ),
                  color: CupertinoColors.systemBackground.resolveFrom(context),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Select Year',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      color: CupertinoColors.activeBlue,
                      borderRadius: BorderRadius.circular(8),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Done',
                        style: TextStyle(
                          color: CupertinoColors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 40.0,
                  onSelectedItemChanged: (int index) {
                    setState(() {
                      _selectedYear = years[index];
                    });
                  },
                  scrollController: FixedExtentScrollController(
                    initialItem: 0,
                  ),
                  children: years.map((year) => Center(
                    child: Text(
                      year.toString(),
                      style: const TextStyle(fontSize: 18),
                    ),
                  )).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _clearForm() {
    _logger.i('Clearing form fields');
    setState(() {
      _numberCtrl.clear();
      _cvvCtrl.clear();
      _holderNameCtrl.clear();
      _countryCode = null;
    });
    _formKey.currentState?.reset();
    _logger.i('Form cleared successfully');
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_countryCode == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select issuing country')));
      return;
    }
    if (_selectedMonth == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please select expiration month')));
      return;
    }
    if (_selectedYear == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please select expiration year')));
      return;
    }
    context.read<CardCubit>().submit(
          number: _numberCtrl.text,
          cvv: _cvvCtrl.text,
          expMonth: _selectedMonth!,
          expYear: _selectedYear!,
          countryCode: _countryCode!,
          holderName: _holderNameCtrl.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Card Validator'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: BlocConsumer<CardCubit, CardState>(
        listener: (context, state) {
          if (state.status == CardStatus.failure && state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          } else if (state.status == CardStatus.success) {
            setState(() {
              _showSuccessMessage = true;
            });
            _clearForm();
            Future.delayed(const Duration(seconds: 3), () {
              if (mounted) {
                setState(() {
                  _showSuccessMessage = false;
                });
              }
            });
          }
        },
        builder: (context, state) {
          final cubit = context.read<CardCubit>();
          final inferred = cubit.inferCardType(_numberCtrl.text);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_countryCode != null)
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info, color: Colors.blue.shade700),
                              const SizedBox(width: 8),
                              Text(
                                'Requirements for $_countryCode',
                                style: TextStyle(
                                  color: Colors.blue.shade700,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Builder(
                            builder: (context) {
                              final requirements = context.read<CardCubit>().getRequirementsForCountry(_countryCode!);
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '• Card number: ${requirements.maxCardNumberLength} digits',
                                    style: TextStyle(
                                      color: Colors.blue.shade700,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    '• CVV: ${requirements.cvvLength} digits',
                                    style: TextStyle(
                                      color: Colors.blue.shade700,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    '• Supported types: ${requirements.allowedCardTypes.join(', ')}',
                                    style: TextStyle(
                                      color: Colors.blue.shade700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                if (state.bannedCountries.isNotEmpty)
                  Card(
                    color: Colors.orange.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(Icons.warning, color: Colors.orange.shade700),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Banned countries: ${state.bannedCountries.join(', ')}',
                              style: TextStyle(
                                color: Colors.orange.shade700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_showSuccessMessage)
                  SuccessMessage(
                    message: 'Card saved successfully for this session!',
                    onDismiss: () {
                      setState(() {
                        _showSuccessMessage = false;
                      });
                    },
                  ),
                const SizedBox(height: 16),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _holderNameCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Account Holder Name',
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter account holder name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _numberCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: _countryCode != null 
                            ? context.read<CardCubit>().getRequirementsForCountry(_countryCode!).maxCardNumberLength 
                            : 16,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: 'Card Number',
                          counterText: '',
                          suffixIcon: IconButton(
                            onPressed: _scan,
                            icon: const Icon(Icons.photo_camera),
                            tooltip: 'Scan',
                          ),
                          helperText: _countryCode != null 
                              ? '${inferred == 'Unknown' ? 'Unknown type' : inferred} • ${context.read<CardCubit>().getRequirementsForCountry(_countryCode!).maxCardNumberLength} digits required'
                              : inferred == 'Unknown' ? null : inferred,
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Enter card number';
                          if (_countryCode != null) {
                            final requirements = context.read<CardCubit>().getRequirementsForCountry(_countryCode!);
                            if (v.length != requirements.maxCardNumberLength) {
                              return 'Card number must be ${requirements.maxCardNumberLength} digits for $_countryCode';
                            }
                          } else if (v.length != 16) {
                            return 'Card number must be 16 digits';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: _showMonthPicker,
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Exp. Month',
                                  prefixIcon: Icon(Icons.calendar_month),
                                ),
                                child: Text(
                                  _selectedMonth != null 
                                      ? _selectedMonth.toString().padLeft(2, '0')
                                      : 'Select Month',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: _selectedMonth != null ? Colors.black : Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InkWell(
                              onTap: _showYearPicker,
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Exp. Year',
                                  prefixIcon: Icon(Icons.calendar_today),
                                ),
                                child: Text(
                                  _selectedYear != null 
                                      ? _selectedYear.toString()
                                      : 'Select Year',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: _selectedYear != null ? Colors.black : Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _cvvCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: _countryCode != null 
                            ? context.read<CardCubit>().getRequirementsForCountry(_countryCode!).cvvLength 
                            : 3,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: 'CVV',
                          counterText: '',
                          prefixIcon: const Icon(Icons.security),
                          helperText: _countryCode != null 
                              ? '${context.read<CardCubit>().getRequirementsForCountry(_countryCode!).cvvLength} digits required for $_countryCode'
                              : null,
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Enter CVV';
                          if (_countryCode != null) {
                            final requirements = context.read<CardCubit>().getRequirementsForCountry(_countryCode!);
                            if (v.length != requirements.cvvLength) {
                              return 'CVV must be ${requirements.cvvLength} digits for $_countryCode';
                            }
                          } else if (v.length != 3) {
                            return 'CVV must be 3 digits';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickCountry,
                              icon: const Icon(Icons.flag),
                              label: Text(_countryCode == null
                                  ? 'Issuing Country'
                                  : 'Country: $_countryCode'),
                            ),
                          ),

                          FilledButton(
                            onPressed: state.status == CardStatus.submitting ? null : _submit,
                            child: state.status == CardStatus.submitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('Submit'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Text('Captured this session', style: theme.textTheme.titleMedium),
                    const Spacer(),
                    if (state.saved.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          context.read<CardCubit>().clearSession();
                        },
                        child: const Text('Clear All'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (state.saved.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(
                      child: Text(
                        'No cards captured yet',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  )
                else
                  ...state.saved.map((card) => CardListItem(
                    card: card,
                    onEdit: () => _editCard(card),
                    onDelete: () => _deleteCard(card),
                  ))
              ],
            ),
          );
        },
      ),
    );
  }
}


