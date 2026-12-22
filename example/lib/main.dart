import 'package:greelogix_currency_formatter/greelogix_currency_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const CurrencyFormatterExampleApp());
}

class CurrencyFormatterExampleApp extends StatelessWidget {
  const CurrencyFormatterExampleApp({super.key});

  static const _seedColor = Color(0xFF4F46E5);

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
    );
    final darkColorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    );

    return MaterialApp(
      title: 'Currency Formatter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: colorScheme.surfaceContainerLowest,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.45,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: colorScheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: darkColorScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: darkColorScheme.surfaceContainerLowest,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: darkColorScheme.surfaceContainerHighest.withValues(
            alpha: 0.45,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: darkColorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
      home: const DemoHomePage(),
    );
  }
}

class DemoHomePage extends StatefulWidget {
  const DemoHomePage({super.key});

  @override
  State<DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<DemoHomePage> {
  final _amountController = TextEditingController(text: '1234567.89');

  String _selectedCurrency = 'USD';
  String _selectedLocale = 'en_US';
  int _decimalDigits = 2;
  bool _useCompact = false;
  bool _showPlusSign = false;
  bool _useSymbol = true;
  bool _symbolOnLeft = true;
  bool _spaceBetween = false;
  bool _groupingEnabled = true;

  static const _currencies = [
    'USD',
    'EUR',
    'GBP',
    'INR',
    'PKR',
    'JPY',
    'AUD',
    'CAD',
    'CHF',
    'BRL',
  ];

  static const _locales = {
    'en_US': 'English (US)',
    'de_DE': 'German',
    'fr_FR': 'French',
    'en_IN': 'English (India)',
    'ja_JP': 'Japanese',
    'en_GB': 'English (UK)',
  };

  CurrencyFormatOptions get _options => CurrencyFormatOptions(
    locale: _selectedLocale,
    currencyCode: _selectedCurrency,
    decimalDigits: _decimalDigits,
    showPlusSign: _showPlusSign,
    useSymbol: _useSymbol,
    symbolOnLeft: _symbolOnLeft,
    spaceBetweenSymbolAndAmount: _spaceBetween,
    groupingEnabled: _groupingEnabled,
  );

  String? get _formatted {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || !amount.isFinite) return null;
    return _useCompact
        ? CurrencyFormatter.formatCompact(amount, options: _options)
        : CurrencyFormatter.format(amount, options: _options);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _applyPreset(_DemoPreset preset) {
    setState(() {
      _amountController.text = preset.amount;
      _selectedCurrency = preset.currency;
      _selectedLocale = preset.locale;
      _decimalDigits = preset.decimals;
      _useCompact = preset.compact;
    });
  }

  Future<void> _copyToClipboard(String value) async {
    String message;
    try {
      await Clipboard.setData(ClipboardData(text: value));
      message = 'Copied "$value"';
    } on PlatformException {
      message =
          'Clipboard unavailable. Check your clipboard permissions and try again.';
    } on MissingPluginException {
      message = 'Copy is unavailable on this platform.';
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final formatted = _formatted;
    final parsed = formatted == null
        ? null
        : CurrencyFormatter.parse(formatted, options: _options);
    final VoidCallback? copy = formatted == null
        ? null
        : () => _copyToClipboard(formatted);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              centerTitle: false,
              title: const Text('Currency Formatter'),
              actions: [
                IconButton(
                  tooltip: 'Copy output',
                  onPressed: copy,
                  icon: const Icon(Icons.copy_rounded),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: _PreviewHero(
                  formatted: formatted ?? '—',
                  compact: _useCompact,
                  currency: _selectedCurrency,
                  locale: _selectedLocale,
                  parsed: parsed,
                  onCopy: copy,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Text(
                  'Amount',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    errorText: formatted == null
                        ? 'Enter a valid amount'
                        : null,
                    hintText: 'Enter amount',
                    prefixIcon: const Icon(Icons.payments_outlined),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: _SectionHeader(
                  title: 'Currency',
                  subtitle: CurrencyFormatter.symbolFor(_selectedCurrency),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _currencies.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final code = _currencies[index];
                    final selected = code == _selectedCurrency;
                    final symbol = CurrencyFormatter.symbolFor(code);

                    return FilterChip(
                      label: Text('$symbol  $code'),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) =>
                          setState(() => _selectedCurrency = code),
                      labelStyle: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: _DropdownField<String>(
                        label: 'Locale',
                        value: _selectedLocale,
                        items: _locales.entries
                            .map(
                              (entry) => DropdownMenuItem(
                                value: entry.key,
                                child: Text(entry.value),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _selectedLocale = value!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DropdownField<int>(
                        label: 'Decimals',
                        value: _decimalDigits,
                        items: const [0, 1, 2, 3]
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text('$value digits'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _decimalDigits = value!),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: _SectionHeader(title: 'Format style'),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('Standard'),
                      icon: Icon(Icons.receipt_long_outlined, size: 18),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('Compact'),
                      icon: Icon(Icons.compress, size: 18),
                    ),
                  ],
                  selected: {_useCompact},
                  onSelectionChanged: (selection) =>
                      setState(() => _useCompact = selection.first),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: _SectionHeader(title: 'Display options'),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _OptionChip(
                      label: 'Symbol',
                      icon: Icons.tag,
                      selected: _useSymbol,
                      onChanged: (value) => setState(() => _useSymbol = value),
                    ),
                    _OptionChip(
                      label: 'Plus sign',
                      icon: Icons.add,
                      selected: _showPlusSign,
                      onChanged: (value) =>
                          setState(() => _showPlusSign = value),
                    ),
                    _OptionChip(
                      label: 'Symbol left',
                      icon: Icons.format_align_left,
                      selected: _symbolOnLeft,
                      onChanged: (value) =>
                          setState(() => _symbolOnLeft = value),
                    ),
                    _OptionChip(
                      label: 'Space',
                      icon: Icons.space_bar,
                      selected: _spaceBetween,
                      onChanged: (value) =>
                          setState(() => _spaceBetween = value),
                    ),
                    _OptionChip(
                      label: 'Grouping',
                      icon: Icons.more_horiz,
                      selected: _groupingEnabled,
                      onChanged: (value) =>
                          setState(() => _groupingEnabled = value),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 12),
                child: _SectionHeader(
                  title: 'Presets',
                  subtitle: 'Tap to load a sample',
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 132,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _presets.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final preset = _presets[index];
                    final options = CurrencyFormatOptions(
                      locale: preset.locale,
                      currencyCode: preset.currency,
                      decimalDigits: preset.decimals,
                    );
                    final amount = double.tryParse(preset.amount) ?? 0;
                    final preview = preset.compact
                        ? CurrencyFormatter.formatCompact(
                            amount,
                            options: options,
                          )
                        : CurrencyFormatter.format(amount, options: options);

                    return _PresetCard(
                      title: preset.title,
                      subtitle: preset.subtitle,
                      preview: preview,
                      onTap: () => _applyPreset(preset),
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

class _PreviewHero extends StatelessWidget {
  const _PreviewHero({
    required this.formatted,
    required this.compact,
    required this.currency,
    required this.locale,
    required this.parsed,
    required this.onCopy,
  });

  final String formatted;
  final bool compact;
  final String currency;
  final String locale;
  final double? parsed;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primary,
            Color.lerp(colorScheme.primary, colorScheme.tertiary, 0.55)!,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  compact ? 'Compact' : 'Standard',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              IconButton.filledTonal(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  foregroundColor: Colors.white,
                ),
                onPressed: onCopy,
                icon: const Icon(Icons.copy_rounded, size: 18),
                tooltip: 'Copy',
              ),
            ],
          ),
          const SizedBox(height: 20),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatted,
              style: theme.textTheme.displaySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetaChip(label: currency, icon: Icons.paid_outlined),
              _MetaChip(label: locale, icon: Icons.language),
              if (parsed != null)
                _MetaChip(
                  label: 'Parse → $parsed',
                  icon: Icons.sync_alt_rounded,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.9)),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(width: 8),
          Text(
            subtitle!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: onChanged,
    );
  }
}

class _PresetCard extends StatelessWidget {
  const _PresetCard({
    required this.title,
    required this.subtitle,
    required this.preview,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String preview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 220,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Text(
                  preview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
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

class _DropdownField<T> extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          isDense: true,
          value: value,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _DemoPreset {
  const _DemoPreset({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.currency,
    required this.locale,
    required this.decimals,
    this.compact = false,
  });

  final String title;
  final String subtitle;
  final String amount;
  final String currency;
  final String locale;
  final int decimals;
  final bool compact;
}

const _presets = [
  _DemoPreset(
    title: 'US Standard',
    subtitle: 'en_US · USD',
    amount: '1234567.89',
    currency: 'USD',
    locale: 'en_US',
    decimals: 2,
  ),
  _DemoPreset(
    title: 'German Euro',
    subtitle: 'de_DE · EUR',
    amount: '9876543.21',
    currency: 'EUR',
    locale: 'de_DE',
    decimals: 2,
  ),
  _DemoPreset(
    title: 'Indian Rupee',
    subtitle: 'en_IN · INR',
    amount: '999999',
    currency: 'INR',
    locale: 'en_IN',
    decimals: 2,
  ),
  _DemoPreset(
    title: 'Compact GBP',
    subtitle: '5M compact notation',
    amount: '5000000',
    currency: 'GBP',
    locale: 'en_GB',
    decimals: 0,
    compact: true,
  ),
  _DemoPreset(
    title: 'Japanese Yen',
    subtitle: 'ja_JP · no decimals',
    amount: '150000',
    currency: 'JPY',
    locale: 'ja_JP',
    decimals: 0,
  ),
];
