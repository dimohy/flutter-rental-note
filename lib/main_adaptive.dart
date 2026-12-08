import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';

void main() => runApp(const AdaptiveRentalApp());

class AdaptiveRentalApp extends StatefulWidget {
  const AdaptiveRentalApp({super.key});

  @override
  State<AdaptiveRentalApp> createState() => _AdaptiveRentalAppState();
}

class _AdaptiveRentalAppState extends State<AdaptiveRentalApp> {
  var _locale = const Locale('ko');
  var _themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) => MaterialApp(
    locale: _locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(colorSchemeSeed: const Color(0xFF175E51)),
    darkTheme: ThemeData(
      brightness: Brightness.dark,
      colorSchemeSeed: const Color(0xFF175E51),
    ),
    themeMode: _themeMode,
    home: AdaptiveLoanScreen(
      switchLanguage: () => setState(() {
        _locale = Locale(_locale.languageCode == 'ko' ? 'en' : 'ko');
      }),
      switchTheme: () => setState(() {
        _themeMode = _themeMode == ThemeMode.light
            ? ThemeMode.dark
            : ThemeMode.light;
      }),
    ),
  );
}

class AdaptiveLoanScreen extends StatefulWidget {
  const AdaptiveLoanScreen({
    required this.switchLanguage,
    required this.switchTheme,
    super.key,
  });

  final VoidCallback switchLanguage;
  final VoidCallback switchTheme;

  @override
  State<AdaptiveLoanScreen> createState() => _AdaptiveLoanScreenState();
}

class _AdaptiveLoanScreenState extends State<AdaptiveLoanScreen> {
  bool _selected = false;
  bool _queued = false;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.title),
        actions: [
          IconButton(
            tooltip: strings.language,
            onPressed: widget.switchLanguage,
            icon: const Icon(Icons.language),
          ),
          IconButton(
            tooltip: strings.theme,
            onPressed: widget.switchTheme,
            icon: const Icon(Icons.brightness_6_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Keep selection outside the branches that change the layout.
            if (constraints.maxWidth >= 650) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 270, child: _list(strings)),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: _selected
                        ? _detail(strings)
                        : Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(strings.selectLoan),
                          ),
                  ),
                ],
              );
            }
            return _selected
                ? _detail(strings, showBack: true)
                : _list(strings);
          },
        ),
      ),
    );
  }

  Widget _list(AppLocalizations strings) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(strings.loans, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 12),
      ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: const Icon(Icons.handyman_outlined),
        selected: _selected,
        onTap: () => setState(() => _selected = true),
        title: Text(strings.drill),
        trailing: const Icon(Icons.chevron_right),
      ),
    ],
  );

  Widget _detail(AppLocalizations strings, {bool showBack = false}) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      if (showBack)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => setState(() => _selected = false),
            icon: const Icon(Icons.arrow_back),
            label: Text(strings.loans),
          ),
        ),
      Text(strings.detail, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 16),
      Text(strings.drill, style: Theme.of(context).textTheme.titleLarge),
      Semantics(
        liveRegion: true,
        child: Text(_queued ? strings.queued : strings.onLoan),
      ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: _queued ? null : () => setState(() => _queued = true),
        child: Text(strings.queueReturn),
      ),
    ],
  );
}
