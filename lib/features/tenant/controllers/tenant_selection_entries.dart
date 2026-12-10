import 'package:claep/features/tenant/models/tenant_config.dart';

/// One row of the Gemeinde selection list.
sealed class TenantSelectionEntry {
  const TenantSelectionEntry();
}

/// A demo Gemeinde, shown above the letters.
final class TenantSelectionDemo extends TenantSelectionEntry {
  const TenantSelectionDemo(this.tenant, this.label);

  final TenantConfig tenant;
  final String label;
}

/// Heading before the first Gemeinde of a letter.
final class TenantSelectionLetter extends TenantSelectionEntry {
  const TenantSelectionLetter(this.letter);

  final String letter;
}

final class TenantSelectionTenant extends TenantSelectionEntry {
  const TenantSelectionTenant(this.tenant);

  final TenantConfig tenant;
}

/// Lower case with umlauts and ß folded, so „su“ finds „Süderbrarup“ and
/// „Ölsdorf“ sorts under O.
String foldForSearch(String value) => value
    .toLowerCase()
    .replaceAll('ä', 'a')
    .replaceAll('ö', 'o')
    .replaceAll('ü', 'u')
    .replaceAll('ß', 'ss');

/// Rows of the selection list. Without [query]: demo Gemeinden first (one
/// is called „Demo-Modus“, several `Demo - Name`), then all others by
/// name with a letter heading each. With [query]: only the other Gemeinden
/// whose name starts with it, without headings.
List<TenantSelectionEntry> buildTenantSelectionEntries(
  List<TenantConfig> tenants, {
  String query = '',
}) {
  final regular = tenants.where((t) => !t.isDemo).toList()
    ..sort((a, b) => foldForSearch(a.name).compareTo(foldForSearch(b.name)));

  final search = foldForSearch(query.trim());
  if (search.isNotEmpty) {
    return [
      for (final tenant in regular)
        if (foldForSearch(tenant.name).startsWith(search))
          TenantSelectionTenant(tenant),
    ];
  }

  final demos = tenants.where((t) => t.isDemo).toList()
    ..sort((a, b) => foldForSearch(a.name).compareTo(foldForSearch(b.name)));

  final entries = <TenantSelectionEntry>[
    for (final demo in demos)
      TenantSelectionDemo(
        demo,
        demos.length == 1 ? 'Demo-Modus' : 'Demo - ${demo.name}',
      ),
  ];
  String? currentLetter;
  for (final tenant in regular) {
    final letter = _letterOf(tenant.name);
    if (letter != currentLetter) {
      entries.add(TenantSelectionLetter(letter));
      currentLetter = letter;
    }
    entries.add(TenantSelectionTenant(tenant));
  }
  return entries;
}

String _letterOf(String name) {
  final folded = foldForSearch(name.trim());
  final first = folded.isEmpty ? '' : folded[0];
  return RegExp('[a-z]').hasMatch(first) ? first.toUpperCase() : '#';
}
