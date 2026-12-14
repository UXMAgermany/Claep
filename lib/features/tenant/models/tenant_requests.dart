/// "In welchem Bereich arbeitest du?" of the contact form. [cmsKey] matches
/// `CONTACT_AREAS` in the central CMS (plugin tenant-registry).
enum ContactArea {
  verwaltung('Verwaltung', 'verwaltung'),
  jugendpflege('Jugendpflege', 'jugendpflege'),
  politik('Politik', 'politik'),
  schuleBildung('Schule/Bildung', 'schule-bildung'),
  soziales('Soziales', 'soziales'),
  sonstiges('Sonstiges', 'sonstiges');

  const ContactArea(this.label, this.cmsKey);

  final String label;
  final String cmsKey;
}

/// "Gemeinde vorschlagen": a Gemeinde where CLÄP is missing.
class TenantSuggestion {
  const TenantSuggestion({
    required this.name,
    this.region = '',
    this.reason = '',
  });

  final String name;
  final String region;
  final String reason;

  Map<String, dynamic> toJson() => _withoutBlanks({
        'name': name,
        'region': region,
        'reason': reason,
      });
}

/// "Kontakt aufnehmen": someone who wants CLÄP for their Gemeinde.
class ContactRequest {
  const ContactRequest({
    required this.name,
    required this.email,
    required this.municipality,
    this.area,
    this.message = '',
  });

  final String name;
  final String email;
  final String municipality;
  final ContactArea? area;
  final String message;

  Map<String, dynamic> toJson() => _withoutBlanks({
        'name': name,
        'email': email,
        'municipality': municipality,
        'area': area?.cmsKey ?? '',
        'message': message,
      });
}

/// Trimmed values; empty ones are left out, as the CMS treats them as unset.
Map<String, dynamic> _withoutBlanks(Map<String, String> fields) => {
      for (final MapEntry(:key, :value) in fields.entries)
        if (value.trim().isNotEmpty) key: value.trim(),
    };
