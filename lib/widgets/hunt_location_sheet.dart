import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_strings.dart';
import '../models/hunt_catch.dart';
import '../providers/locale_provider.dart';

Future<void> showHuntLocationSheet(
  BuildContext context, {
  required List<HuntCatch> catches,
  required Future<Map<String, String>> hunterNames,
  required ValueChanged<HuntCatch> onPhotoTap,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _HuntLocationSheet(
      catches: catches,
      hunterNames: hunterNames,
      onPhotoTap: onPhotoTap,
    ),
  );
}

class _HuntLocationSheet extends ConsumerWidget {
  const _HuntLocationSheet({
    required this.catches,
    required this.hunterNames,
    required this.onPhotoTap,
  });

  final List<HuntCatch> catches;
  final Future<Map<String, String>> hunterNames;
  final ValueChanged<HuntCatch> onPhotoTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(localeProvider);
    String tr(String key) => AppStrings.translate(key, language);
    final dateFormatter = MaterialLocalizations.of(context);

    return SafeArea(
      top: false,
      child: DraggableScrollableSheet(
        initialChildSize: catches.length > 1 ? .78 : .68,
        minChildSize: .42,
        maxChildSize: .94,
        expand: false,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFF07120C),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: Color(0xFF3DEB6D), width: 1.2),
            ),
          ),
          child: FutureBuilder<Map<String, String>>(
            future: hunterNames,
            builder: (context, snapshot) {
              final names = snapshot.data ?? const <String, String>{};
              return ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white30,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFF14331E),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color:
                                const Color(0xFF3FEA6E).withValues(alpha: .5),
                          ),
                        ),
                        child: const Icon(
                          Icons.forest,
                          color: Color(0xFF65F889),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('hunt_records'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 19,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${catches.length} ${tr('hunts_at_location')}',
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: MaterialLocalizations.of(context)
                            .closeButtonTooltip,
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: Colors.white70),
                      ),
                    ],
                  ),
                  if (snapshot.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        tr('hunter_names_load_failed'),
                        style: const TextStyle(color: Colors.orangeAccent),
                      ),
                    )
                  else if (snapshot.connectionState == ConnectionState.waiting)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: LinearProgressIndicator(
                        minHeight: 2,
                        color: Color(0xFF45F176),
                        backgroundColor: Color(0xFF17251C),
                      ),
                    ),
                  const SizedBox(height: 12),
                  if (catches.length == 1)
                    _HuntCatchCard(
                      hunt: catches.single,
                      hunterName: names[catches.single.userId],
                      language: language,
                      dateFormatter: dateFormatter,
                      tr: tr,
                      onPhotoTap: onPhotoTap,
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D1C12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .08),
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            dividerColor: Colors.transparent,
                            splashColor:
                                const Color(0xFF42F477).withValues(alpha: .08),
                          ),
                          child: ExpansionTile(
                            initiallyExpanded: true,
                            tilePadding: const EdgeInsetsDirectional.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            childrenPadding:
                                const EdgeInsetsDirectional.fromSTEB(
                              12,
                              0,
                              12,
                              12,
                            ),
                            leading: const Icon(
                              Icons.location_on_outlined,
                              color: Color(0xFF55EF79),
                            ),
                            title: Text(
                              tr('hunt_records'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            children: [
                              for (final hunt in catches)
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: _HuntCatchCard(
                                    hunt: hunt,
                                    hunterName: names[hunt.userId],
                                    language: language,
                                    dateFormatter: dateFormatter,
                                    tr: tr,
                                    onPhotoTap: onPhotoTap,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HuntCatchCard extends StatelessWidget {
  const _HuntCatchCard({
    required this.hunt,
    required this.hunterName,
    required this.language,
    required this.dateFormatter,
    required this.tr,
    required this.onPhotoTap,
  });

  final HuntCatch hunt;
  final String? hunterName;
  final AppLanguage language;
  final MaterialLocalizations dateFormatter;
  final String Function(String) tr;
  final ValueChanged<HuntCatch> onPhotoTap;

  @override
  Widget build(BuildContext context) {
    final imageUrl = hunt.imageUrl;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF102017),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: .09)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: imageUrl == null || imageUrl.isEmpty
                ? null
                : () => onPhotoTap(hunt),
            child: SizedBox(
              height: 172,
              child: imageUrl == null || imageUrl.isEmpty
                  ? _PhotoPlaceholder(
                      preyType: hunt.preyType,
                      message: tr('hunt_photo_unavailable'),
                    )
                  : Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _PhotoPlaceholder(
                        preyType: hunt.preyType,
                        message: tr('hunt_photo_unavailable'),
                      ),
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF4CF279),
                          ),
                        );
                      },
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hunt.preyType.label(language),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _HuntMetadataRow(
                  icon: Icons.person_outline,
                  label: tr('hunter_label'),
                  value: hunterName == null || hunterName!.trim().isEmpty
                      ? tr('hunter_name_unavailable')
                      : hunterName!.trim(),
                ),
                const SizedBox(height: 8),
                _HuntMetadataRow(
                  icon: Icons.calendar_month_outlined,
                  label: tr('hunt_date_label'),
                  value: dateFormatter.formatFullDate(hunt.createdAt.toLocal()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HuntMetadataRow extends StatelessWidget {
  const _HuntMetadataRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: const Color(0xFF56EC79)),
        const SizedBox(width: 8),
        Text(label,
            style: const TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({
    required this.preyType,
    required this.message,
  });

  final PreyType preyType;
  final String message;

  IconData get _icon {
    switch (preyType) {
      case PreyType.perdrix:
        return Icons.egg_alt_outlined;
      case PreyType.lievre:
        return Icons.cruelty_free_outlined;
      case PreyType.sanglier:
        return Icons.pets;
      case PreyType.caille:
        return Icons.flutter_dash;
      case PreyType.tourtereau:
        return Icons.air;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF0B2616),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon, size: 38, color: const Color(0xFF68F48A)),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
