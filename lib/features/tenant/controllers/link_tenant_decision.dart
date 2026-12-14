/// What happens with an incoming link, based on the Gemeinde it names (`t`)
/// and the chosen one. A link never switches the Gemeinde: switching logs out
/// and clears local data, so it only runs via „Andere Gemeinde auswählen“.
enum LinkTenantDecision {
  /// Same Gemeinde, or an old link without `t`.
  open,

  /// Belongs to another Gemeinde — show a hint, stay where the user is.
  otherTenant,

  /// No Gemeinde chosen yet — offer the one from the link.
  chooseTenant,

  /// No Gemeinde chosen and the link names none — keep the selection.
  ignore,
}

LinkTenantDecision decideLinkTenant({
  required String? linkSlug,
  required String? currentSlug,
}) {
  if (currentSlug == null) {
    return linkSlug == null
        ? LinkTenantDecision.ignore
        : LinkTenantDecision.chooseTenant;
  }
  if (linkSlug == null || linkSlug == currentSlug) {
    return LinkTenantDecision.open;
  }
  return LinkTenantDecision.otherTenant;
}

String otherTenantMessage(String currentTenantName) =>
    'Dieser Inhalt gehört zu einer anderen Gemeinde. '
    'Du bist gerade in der Gemeinde „$currentTenantName“. '
    'Wechseln kannst du in den Einstellungen unter „Andere Gemeinde auswählen“.';

String chooseTenantFromLinkMessage(String tenantName) =>
    'Dieser Link gehört zur Gemeinde „$tenantName“. '
    'Möchtest du diese Gemeinde wählen?';

const kLinkTenantNotFoundMessage =
    'Die Gemeinde aus dem Link wurde nicht gefunden. '
    'Bitte wähle deine Gemeinde.';

const kFeatureUnavailableMessage =
    'Diese Funktion ist in deiner Gemeinde nicht verfügbar.';
