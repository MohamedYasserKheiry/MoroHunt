import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/moroccan_cities.dart';
import '../l10n/app_strings.dart';
import '../providers/locale_provider.dart';

/// Searchable Moroccan-cities picker, shown as a bottom sheet. Shared
/// between the sign-up flow and profile editing so both look and
/// behave identically. Returns the picked city string via
/// `Navigator.pop(context, city)`, or null if dismissed.
Future<String?> showCityPickerSheet(BuildContext context) {
  final textDirection = Directionality.of(context);
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF1C1F1A),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => Directionality(
      textDirection: textDirection,
      child: const _CityPickerSheet(),
    ),
  );
}

class _CityPickerSheet extends ConsumerStatefulWidget {
  const _CityPickerSheet();

  @override
  ConsumerState<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends ConsumerState<_CityPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(localeProvider);
    String tr(String key) => AppStrings.translate(key, language);
    final filtered = moroccanCities.where((c) => c.contains(_query)).toList();

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SizedBox(
        height: 420,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tr('choose_city'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              textAlign: TextAlign.start,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: tr('city_search_hint'),
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFF16221B),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: Colors.white.withValues(alpha: .1),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        tr('city_no_results'),
                        style: const TextStyle(color: Colors.white54),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) => ListTile(
                        title: Text(filtered[index],
                            textAlign: TextAlign.start,
                            style: const TextStyle(color: Colors.white)),
                        onTap: () => Navigator.pop(context, filtered[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
