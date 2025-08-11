import 'package:equatable/equatable.dart';

class CardRequirements extends Equatable {
  const CardRequirements({
    required this.maxCardNumberLength,
    required this.cvvLength,
    required this.allowedCardTypes,
    this.requireCvv = true,
    this.requireExpiry = true,
    this.requireHolderName = true,
    this.requireCountry = true,
    this.minCvvLength = 3,
    this.maxCvvLength = 4,
  });

  final int maxCardNumberLength;
  final int cvvLength;
  final List<String> allowedCardTypes;
  final bool requireCvv;
  final bool requireExpiry;
  final bool requireHolderName;
  final bool requireCountry;
  final int minCvvLength;
  final int maxCvvLength;

  static const CardRequirements defaultRequirements = CardRequirements(
    maxCardNumberLength: 16,
    cvvLength: 3,
    allowedCardTypes: ['Visa', 'MasterCard', 'AmEx', 'Discover'],
  );

  static const Map<String, CardRequirements> countryRequirements = {
    'US': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'AmEx', 'Discover']),
    'CA': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'AmEx', 'Discover']),
    
    'GB': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'AmEx']),
    'DE': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard']),
    'FR': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'AmEx']),
    'IT': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard']),
    'ES': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard']),
    
    'JP': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'JCB']),
    'KR': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard']),
    'CN': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'UnionPay']),
    'IN': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'RuPay']),
    
    'AU': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'AmEx']),
    'NZ': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'AmEx']),
    
    'BR': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'Elo']),
    'MX': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'AmEx']),
    'AR': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard']),
    
    'AE': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'AmEx']),
    'SA': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard']),
    'IL': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard']),
    
    'ZA': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard']),
    'EG': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard']),
    'NG': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard']),
    
    'RU': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'Mir']),
    'TR': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'Troy']),
    'TH': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'JCB']),
    'MY': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'JCB']),
    'SG': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'JCB']),
    'ID': CardRequirements(maxCardNumberLength: 16, cvvLength: 3, allowedCardTypes: ['Visa', 'MasterCard', 'JCB']),
  };

  static CardRequirements getRequirementsForCountry(String countryCode) {
    return countryRequirements[countryCode.toUpperCase()] ?? defaultRequirements;
  }

  @override
  List<Object?> get props => [
        maxCardNumberLength,
        cvvLength,
        allowedCardTypes,
        requireCvv,
        requireExpiry,
        requireHolderName,
        requireCountry,
        minCvvLength,
        maxCvvLength,
      ];
}
