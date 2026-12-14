import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:claep/features/auth/controllers/auth_provider.dart';
import 'package:claep/features/surveys/controllers/surveys_controller.dart';
import 'package:claep/features/surveys/data/demo_surveys.dart';
import 'package:claep/features/surveys/models/survey_model.dart';
import 'package:claep/features/tenant/controllers/demo_guest_provider.dart';
import 'package:claep/main.dart';
import 'package:claep/shared/controllers/paginated_list_notifier.dart';
import 'package:claep/shared/services/api_client.dart';

final surveysControllerProvider = Provider<SurveysController>((ref) {
  final client = ref.watch(strapiClientProvider);
  final prefs = ref.watch(sharedPreferenceProviderGlobal);
  return SurveysController(
    client,
    prefs,
    simulateDemoVotes: ref.watch(demoGuestProvider),
  );
});

class SurveysListNotifier extends PaginatedListNotifier<SurveyEntry> {
  SurveysListNotifier(
    this.controller, {
    SurveyType? initialType,
    bool initialActiveOnly = false,
    required this.useUserAuth,
  })  : _activeType = initialType,
        _activeOnly = initialActiveOnly,
        super(pageSize: 25) {
    fetchInitial();
  }

  final SurveysController controller;

  /// Pinned to the auth state — Riverpod rebuilds the notifier on
  /// login/logout.
  final bool useUserAuth;
  SurveyType? _activeType;
  bool _activeOnly;
  String? _activeGroupDocumentId;
  bool _activeGlobalOnly = false;

  final Set<String> _votedInSessionIds = {};

  bool wasVotedInSession(String surveyId) =>
      _votedInSessionIds.contains(surveyId);

  void markVotedInSession(String surveyId) {
    _votedInSessionIds.add(surveyId);
  }

  /// Drop in-session vote tracking so a fresh fetch re-derives tab membership.
  void clearVotedInSession() {
    _votedInSessionIds.clear();
  }

  @override
  Future<List<SurveyEntry>> fetchPage(int page) {
    return controller.fetchSurveys(
      type: _activeType,
      activeOnly: _activeOnly,
      pageSize: pageSize,
      page: page,
      groupDocumentId: _activeGroupDocumentId,
      globalOnly: _activeGlobalOnly,
      useUserAuth: useUserAuth,
    );
  }

  @override
  List<SurveyEntry>? readCache() {
    // The cache only holds the fully-unfiltered feed; any active filter would
    // surface the wrong list, so skip it.
    if (_activeType != null ||
        _activeOnly ||
        _activeGroupDocumentId != null ||
        _activeGlobalOnly) {
      return null;
    }
    return controller.readCachedSurveys();
  }

  Future<void> fetchSurveys({SurveyType? type, bool activeOnly = false}) async {
    _activeType = type;
    _activeOnly = activeOnly;
    return fetchInitial();
  }

  Future<void> setGroupFilter({
    String? groupDocumentId,
    bool globalOnly = false,
  }) async {
    _activeGroupDocumentId = groupDocumentId;
    _activeGlobalOnly = globalOnly;
    return fetchInitial();
  }

  @override
  Future<void> refresh() async {
    clearVotedInSession();
    return fetchInitial();
  }

  void updateSurveyInList(SurveyEntry updatedSurvey) {
    updateItemInList(
      (survey) => survey.documentId == updatedSurvey.documentId,
      updatedSurvey,
    );
  }

  /// Optimistically bump viewCount for one survey in the current list.
  void incrementViewCount(String documentId) {
    final currentState = state;
    if (currentState is AsyncData<List<SurveyEntry>>) {
      final index =
          currentState.value.indexWhere((s) => s.documentId == documentId);
      if (index == -1) return;
      final survey = currentState.value[index];
      updateItemInList(
        (s) => s.documentId == documentId,
        survey.copyWith(viewCount: survey.viewCount + 1),
      );
    }
  }
}

final surveysListProvider =
    StateNotifierProvider<SurveysListNotifier, AsyncValue<List<SurveyEntry>>>((
      ref,
    ) {
      final controller = ref.watch(surveysControllerProvider);
      return SurveysListNotifier(
        controller,
        useUserAuth: ref.watch(authProvider.select((s) => s.isAuthenticated)),
      );
    });

final surveysListByTypeProvider =
    StateNotifierProvider.family<
      SurveysListNotifier,
      AsyncValue<List<SurveyEntry>>,
      SurveyType?
    >((ref, type) {
      final controller = ref.watch(surveysControllerProvider);
      return SurveysListNotifier(
        controller,
        initialType: type,
        useUserAuth: ref.watch(authProvider.select((s) => s.isAuthenticated)),
      );
    });

/// Surveys of the demo guest under „Fertig"; empty for everyone else.
final demoSurveysProvider = FutureProvider<List<SurveyEntry>>((ref) async {
  if (!ref.watch(demoGuestProvider)) return const [];
  final source = await rootBundle.loadString(kDemoSurveysAsset);
  return parseDemoSurveys(source, now: DateTime.now());
});

final surveyDetailProvider = FutureProvider.family<SurveyEntry, String>((
  ref,
  documentId,
) async {
  final controller = ref.watch(surveysControllerProvider);
  final useUserAuth = ref.watch(authProvider.select((s) => s.isAuthenticated));
  return await controller.fetchSurveyById(documentId, useUserAuth: useUserAuth);
});

class SurveyVoteNotifier extends StateNotifier<AsyncValue<SurveyEntry?>> {
  SurveyVoteNotifier(this.controller, this.surveyId)
    : super(const AsyncValue.loading()) {
    _loadSurvey();
  }

  final SurveysController controller;
  final String surveyId;

  Future<void> _loadSurvey() async {
    try {
      // Only instantiated for authenticated voting flows — useUserAuth: true is safe.
      final survey = await controller.fetchSurveyById(
        surveyId,
        useUserAuth: true,
      );
      state = AsyncValue.data(survey);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> voteOnSurvey(int userId, String optionText) async {
    final currentSurvey = state.value;
    if (currentSurvey == null || currentSurvey.type != SurveyType.multiple) {
      return;
    }

    state = const AsyncValue.loading();

    try {
      final updatedSurvey = await controller.voteOnSurvey(
        surveyId,
        userId,
        optionText,
        currentSurvey.options!,
      );

      state = AsyncValue.data(updatedSurvey);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> voteOnPoll(int userId, bool voteYes) async {
    final currentSurvey = state.value;
    if (currentSurvey == null || currentSurvey.type != SurveyType.yesNo) return;

    state = const AsyncValue.loading();

    try {
      final updatedSurvey = await controller.voteOnPoll(
        surveyId,
        userId,
        voteYes,
      );

      state = AsyncValue.data(updatedSurvey);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  void updateSurvey(SurveyEntry updatedSurvey) {
    state = AsyncValue.data(updatedSurvey);
  }

  Future<void> refresh() async {
    return _loadSurvey();
  }
}

final surveyVoteProvider =
    StateNotifierProvider.family<
      SurveyVoteNotifier,
      AsyncValue<SurveyEntry?>,
      String
    >((ref, surveyId) {
      final controller = ref.watch(surveysControllerProvider);
      return SurveyVoteNotifier(controller, surveyId);
    });
