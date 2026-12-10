import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:claep/features/content/controllers/faq_controller.dart';
import 'package:claep/features/content/controllers/help_controller.dart';
import 'package:claep/features/content/controllers/markdown_texts_controller.dart';
import 'package:claep/features/content/models/faq_model.dart';
import 'package:claep/features/content/models/help_model.dart';
import 'package:claep/features/content/models/markdown_model.dart';
import 'package:claep/features/tenant/controllers/tenant_provider.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/shared/services/api_client.dart';

/// Provider for the HelpController
final helpControllerProvider = Provider<HelpController>((ref) {
  final client = ref.watch(strapiClientProvider);
  return HelpController(client);
});

/// Provider for fetching all help entries
final helpEntriesProvider = FutureProvider<List<HelpEntry>>((ref) async {
  final controller = ref.watch(helpControllerProvider);
  return await controller.fetchHelpEntries();
});

/// Provider for the FaqController
final faqControllerProvider = Provider<FaqController>((ref) {
  final client = ref.watch(strapiClientProvider);
  return FaqController(client);
});

/// Provider for fetching all FAQ entries
final faqEntriesProvider = FutureProvider<List<Faq>>((ref) async {
  final controller = ref.watch(faqControllerProvider);
  return await controller.fetchFaq();
});

/// Provider for the MarkdownTextsController
final markdownTextsControllerProvider =
    Provider<MarkdownTextsController>((ref) {
  final client = ref.watch(strapiClientProvider);
  return MarkdownTextsController(client);
});

/// Provider for fetching the codex
final codexProvider = FutureProvider<Markdown>((ref) async {
  final controller = ref.watch(markdownTextsControllerProvider);
  return await controller.fetchCodex();
});

/// Gemeinde whose imprint and privacy policy are shown: the chosen one, or
/// before a choice (selection screen) the demo Gemeinde of the registry.
/// Null when neither exists; the selection screen then hides the links.
final legalTextsTenantProvider = Provider<TenantConfig?>((ref) {
  final current = ref.watch(currentTenantProvider);
  if (current != null) return current;
  final tenants = ref.watch(tenantListProvider).value ?? const [];
  for (final tenant in tenants) {
    if (tenant.isDemo) return tenant;
  }
  return null;
});

/// Like [strapiClientProvider], but reads [legalTextsTenantProvider], so the
/// legal texts also load without a chosen Gemeinde.
final legalTextsClientProvider = Provider<StrapiClient>((ref) {
  return StrapiClient(
    http.Client(),
    ref.watch(sessionManagerProvider),
    () => ref.read(legalTextsTenantProvider),
  );
});

final _legalTextsControllerProvider = Provider<MarkdownTextsController>((ref) {
  return MarkdownTextsController(ref.watch(legalTextsClientProvider));
});

/// Provider for fetching the privacy policy
final privacyPolicyProvider = FutureProvider<Markdown>((ref) async {
  // Watched so the text reloads when the Gemeinde behind it changes.
  ref.watch(legalTextsTenantProvider);
  final controller = ref.watch(_legalTextsControllerProvider);
  return await controller.fetchPrivacyPolicy();
});

/// Provider for fetching the imprint
final imprintProvider = FutureProvider<Markdown>((ref) async {
  ref.watch(legalTextsTenantProvider);
  final controller = ref.watch(_legalTextsControllerProvider);
  return await controller.fetchImprint();
});

/// Provider for fetching the terms and conditions
final termsProvider = FutureProvider<Markdown>((ref) async {
  final controller = ref.watch(markdownTextsControllerProvider);
  return await controller.fetchTermsAndConditions();
});
