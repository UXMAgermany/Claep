// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i60;
import 'package:claep/features/achievements/models/achievement.dart' as _i62;
import 'package:claep/features/achievements/screens/achievements_landing_page.dart'
    as _i1;
import 'package:claep/features/achievements/screens/achievements_navigation_page.dart'
    as _i2;
import 'package:claep/features/achievements/screens/badge_detail_page.dart'
    as _i4;
import 'package:claep/features/achievements/screens/badges_page.dart' as _i5;
import 'package:claep/features/achievements/screens/leaderboards_page.dart'
    as _i25;
import 'package:claep/features/achievements/screens/qr_scanner_page.dart'
    as _i48;
import 'package:claep/features/auth/screens/auth_page.dart' as _i3;
import 'package:claep/features/auth/screens/login_page.dart' as _i26;
import 'package:claep/features/auth/screens/register_page.dart' as _i49;
import 'package:claep/features/auth/screens/register_success_page.dart' as _i50;
import 'package:claep/features/auth/screens/verification_page.dart' as _i59;
import 'package:claep/features/content/screens/code_of_conduct_page.dart'
    as _i6;
import 'package:claep/features/content/screens/help_navigation_page.dart'
    as _i19;
import 'package:claep/features/content/screens/help_page.dart' as _i20;
import 'package:claep/features/content/screens/imprint_page.dart' as _i24;
import 'package:claep/features/content/screens/privacy_page.dart' as _i35;
import 'package:claep/features/content/screens/terms_page.dart' as _i58;
import 'package:claep/features/events/models/event_model.dart' as _i63;
import 'package:claep/features/events/screens/event_create_page.dart' as _i8;
import 'package:claep/features/events/screens/event_detail_page.dart' as _i9;
import 'package:claep/features/events/screens/events_logged_out_page.dart'
    as _i10;
import 'package:claep/features/events/screens/events_navigation_page.dart'
    as _i11;
import 'package:claep/features/events/screens/events_overview_page.dart'
    as _i12;
import 'package:claep/features/groups/screens/group_create_page.dart' as _i13;
import 'package:claep/features/groups/screens/group_detail_page.dart' as _i14;
import 'package:claep/features/groups/screens/group_edit_page.dart' as _i15;
import 'package:claep/features/groups/screens/group_settings_page.dart' as _i16;
import 'package:claep/features/groups/screens/groups_navigation_page.dart'
    as _i17;
import 'package:claep/features/groups/screens/groups_overview_page.dart'
    as _i18;
import 'package:claep/features/home/screens/home_logged_out_page.dart' as _i21;
import 'package:claep/features/home/screens/home_navigation_page.dart' as _i22;
import 'package:claep/features/home/screens/home_overview_page.dart' as _i23;
import 'package:claep/features/news/models/news_model.dart' as _i64;
import 'package:claep/features/news/screens/news_create_page.dart' as _i29;
import 'package:claep/features/news/screens/news_detail_page.dart' as _i30;
import 'package:claep/features/news/screens/news_logged_out_page.dart' as _i31;
import 'package:claep/features/news/screens/news_navigation_page.dart' as _i32;
import 'package:claep/features/news/screens/news_overview_page.dart' as _i33;
import 'package:claep/features/profile/screens/about/profile_settings_about_page.dart'
    as _i38;
import 'package:claep/features/profile/screens/design/profile_settings_background.dart'
    as _i40;
import 'package:claep/features/profile/screens/design/profile_settings_design_page.dart'
    as _i41;
import 'package:claep/features/profile/screens/design/profile_settings_theme.dart'
    as _i46;
import 'package:claep/features/profile/screens/help/profile_settings_service_adresses_page.dart'
    as _i39;
import 'package:claep/features/profile/screens/help/profile_settings_service_page.dart'
    as _i45;
import 'package:claep/features/profile/screens/help/profile_settings_service_report_page.dart'
    as _i44;
import 'package:claep/features/profile/screens/profile_navigation_page.dart'
    as _i36;
import 'package:claep/features/profile/screens/profile_page.dart' as _i37;
import 'package:claep/features/profile/screens/profile_settings_notifications_page.dart'
    as _i42;
import 'package:claep/features/profile/screens/profile_settings_page.dart'
    as _i43;
import 'package:claep/features/profile/screens/profile_settings_user_page.dart'
    as _i47;
import 'package:claep/features/shorts/screens/shorts_feed_page.dart' as _i51;
import 'package:claep/features/surveys/screens/survey_create_page.dart' as _i52;
import 'package:claep/features/surveys/screens/surveys_logged_out_page.dart'
    as _i53;
import 'package:claep/features/surveys/screens/surveys_navigation_page.dart'
    as _i54;
import 'package:claep/features/surveys/screens/surveys_overview_page.dart'
    as _i55;
import 'package:claep/features/tenant/screens/contact_request_page.dart' as _i7;
import 'package:claep/features/tenant/screens/missing_tenant_page.dart' as _i28;
import 'package:claep/features/tenant/screens/tenant_selection_page.dart'
    as _i56;
import 'package:claep/features/tenant/screens/tenant_suggestion_page.dart'
    as _i57;
import 'package:claep/router/screens/main_page.dart' as _i27;
import 'package:claep/shared/models/notification_model.dart' as _i65;
import 'package:claep/shared/screens/notification_detail_handler_page.dart'
    as _i34;
import 'package:flutter/material.dart' as _i61;

/// generated route for
/// [_i1.AchievementsLandingPage]
class AchievementsLandingRoute extends _i60.PageRouteInfo<void> {
  const AchievementsLandingRoute({List<_i60.PageRouteInfo>? children})
    : super(AchievementsLandingRoute.name, initialChildren: children);

  static const String name = 'AchievementsLandingRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i1.AchievementsLandingPage();
    },
  );
}

/// generated route for
/// [_i2.AchievementsNavigationPage]
class AchievementsNavigationRoute extends _i60.PageRouteInfo<void> {
  const AchievementsNavigationRoute({List<_i60.PageRouteInfo>? children})
    : super(AchievementsNavigationRoute.name, initialChildren: children);

  static const String name = 'AchievementsNavigationRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i2.AchievementsNavigationPage();
    },
  );
}

/// generated route for
/// [_i3.AuthPage]
class AuthRoute extends _i60.PageRouteInfo<void> {
  const AuthRoute({List<_i60.PageRouteInfo>? children})
    : super(AuthRoute.name, initialChildren: children);

  static const String name = 'AuthRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i3.AuthPage();
    },
  );
}

/// generated route for
/// [_i4.BadgeDetailPage]
class BadgeDetailRoute extends _i60.PageRouteInfo<BadgeDetailRouteArgs> {
  BadgeDetailRoute({
    _i61.Key? key,
    required _i62.Achievement achievement,
    List<_i60.PageRouteInfo>? children,
  }) : super(
         BadgeDetailRoute.name,
         args: BadgeDetailRouteArgs(key: key, achievement: achievement),
         initialChildren: children,
       );

  static const String name = 'BadgeDetailRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<BadgeDetailRouteArgs>();
      return _i4.BadgeDetailPage(key: args.key, achievement: args.achievement);
    },
  );
}

class BadgeDetailRouteArgs {
  const BadgeDetailRouteArgs({this.key, required this.achievement});

  final _i61.Key? key;

  final _i62.Achievement achievement;

  @override
  String toString() {
    return 'BadgeDetailRouteArgs{key: $key, achievement: $achievement}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BadgeDetailRouteArgs) return false;
    return key == other.key && achievement == other.achievement;
  }

  @override
  int get hashCode => key.hashCode ^ achievement.hashCode;
}

/// generated route for
/// [_i5.BadgesPage]
class BadgesRoute extends _i60.PageRouteInfo<void> {
  const BadgesRoute({List<_i60.PageRouteInfo>? children})
    : super(BadgesRoute.name, initialChildren: children);

  static const String name = 'BadgesRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i5.BadgesPage();
    },
  );
}

/// generated route for
/// [_i6.CodeOfConductPage]
class CodeOfConductRoute extends _i60.PageRouteInfo<void> {
  const CodeOfConductRoute({List<_i60.PageRouteInfo>? children})
    : super(CodeOfConductRoute.name, initialChildren: children);

  static const String name = 'CodeOfConductRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i6.CodeOfConductPage();
    },
  );
}

/// generated route for
/// [_i7.ContactRequestPage]
class ContactRequestRoute extends _i60.PageRouteInfo<void> {
  const ContactRequestRoute({List<_i60.PageRouteInfo>? children})
    : super(ContactRequestRoute.name, initialChildren: children);

  static const String name = 'ContactRequestRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i7.ContactRequestPage();
    },
  );
}

/// generated route for
/// [_i8.EventCreatePage]
class EventCreateRoute extends _i60.PageRouteInfo<void> {
  const EventCreateRoute({List<_i60.PageRouteInfo>? children})
    : super(EventCreateRoute.name, initialChildren: children);

  static const String name = 'EventCreateRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i8.EventCreatePage();
    },
  );
}

/// generated route for
/// [_i9.EventDetailPage]
class EventDetailRoute extends _i60.PageRouteInfo<EventDetailRouteArgs> {
  EventDetailRoute({
    _i61.Key? key,
    required _i63.EventEntry eventEntry,
    List<_i60.PageRouteInfo>? children,
  }) : super(
         EventDetailRoute.name,
         args: EventDetailRouteArgs(key: key, eventEntry: eventEntry),
         initialChildren: children,
       );

  static const String name = 'EventDetailRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EventDetailRouteArgs>();
      return _i9.EventDetailPage(key: args.key, eventEntry: args.eventEntry);
    },
  );
}

class EventDetailRouteArgs {
  const EventDetailRouteArgs({this.key, required this.eventEntry});

  final _i61.Key? key;

  final _i63.EventEntry eventEntry;

  @override
  String toString() {
    return 'EventDetailRouteArgs{key: $key, eventEntry: $eventEntry}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EventDetailRouteArgs) return false;
    return key == other.key && eventEntry == other.eventEntry;
  }

  @override
  int get hashCode => key.hashCode ^ eventEntry.hashCode;
}

/// generated route for
/// [_i10.EventsLoggedOutPage]
class EventsLoggedOutRoute extends _i60.PageRouteInfo<void> {
  const EventsLoggedOutRoute({List<_i60.PageRouteInfo>? children})
    : super(EventsLoggedOutRoute.name, initialChildren: children);

  static const String name = 'EventsLoggedOutRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i10.EventsLoggedOutPage();
    },
  );
}

/// generated route for
/// [_i11.EventsNavigationPage]
class EventsNavigationRoute extends _i60.PageRouteInfo<void> {
  const EventsNavigationRoute({List<_i60.PageRouteInfo>? children})
    : super(EventsNavigationRoute.name, initialChildren: children);

  static const String name = 'EventsNavigationRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i11.EventsNavigationPage();
    },
  );
}

/// generated route for
/// [_i12.EventsOverviewPage]
class EventsOverviewRoute extends _i60.PageRouteInfo<void> {
  const EventsOverviewRoute({List<_i60.PageRouteInfo>? children})
    : super(EventsOverviewRoute.name, initialChildren: children);

  static const String name = 'EventsOverviewRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i12.EventsOverviewPage();
    },
  );
}

/// generated route for
/// [_i13.GroupCreatePage]
class GroupCreateRoute extends _i60.PageRouteInfo<void> {
  const GroupCreateRoute({List<_i60.PageRouteInfo>? children})
    : super(GroupCreateRoute.name, initialChildren: children);

  static const String name = 'GroupCreateRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i13.GroupCreatePage();
    },
  );
}

/// generated route for
/// [_i14.GroupDetailPage]
class GroupDetailRoute extends _i60.PageRouteInfo<GroupDetailRouteArgs> {
  GroupDetailRoute({
    _i61.Key? key,
    required String documentId,
    List<_i60.PageRouteInfo>? children,
  }) : super(
         GroupDetailRoute.name,
         args: GroupDetailRouteArgs(key: key, documentId: documentId),
         initialChildren: children,
       );

  static const String name = 'GroupDetailRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<GroupDetailRouteArgs>();
      return _i14.GroupDetailPage(key: args.key, documentId: args.documentId);
    },
  );
}

class GroupDetailRouteArgs {
  const GroupDetailRouteArgs({this.key, required this.documentId});

  final _i61.Key? key;

  final String documentId;

  @override
  String toString() {
    return 'GroupDetailRouteArgs{key: $key, documentId: $documentId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! GroupDetailRouteArgs) return false;
    return key == other.key && documentId == other.documentId;
  }

  @override
  int get hashCode => key.hashCode ^ documentId.hashCode;
}

/// generated route for
/// [_i15.GroupEditPage]
class GroupEditRoute extends _i60.PageRouteInfo<GroupEditRouteArgs> {
  GroupEditRoute({
    _i61.Key? key,
    required String documentId,
    List<_i60.PageRouteInfo>? children,
  }) : super(
         GroupEditRoute.name,
         args: GroupEditRouteArgs(key: key, documentId: documentId),
         initialChildren: children,
       );

  static const String name = 'GroupEditRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<GroupEditRouteArgs>();
      return _i15.GroupEditPage(key: args.key, documentId: args.documentId);
    },
  );
}

class GroupEditRouteArgs {
  const GroupEditRouteArgs({this.key, required this.documentId});

  final _i61.Key? key;

  final String documentId;

  @override
  String toString() {
    return 'GroupEditRouteArgs{key: $key, documentId: $documentId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! GroupEditRouteArgs) return false;
    return key == other.key && documentId == other.documentId;
  }

  @override
  int get hashCode => key.hashCode ^ documentId.hashCode;
}

/// generated route for
/// [_i16.GroupSettingsPage]
class GroupSettingsRoute extends _i60.PageRouteInfo<GroupSettingsRouteArgs> {
  GroupSettingsRoute({
    _i61.Key? key,
    required String documentId,
    List<_i60.PageRouteInfo>? children,
  }) : super(
         GroupSettingsRoute.name,
         args: GroupSettingsRouteArgs(key: key, documentId: documentId),
         initialChildren: children,
       );

  static const String name = 'GroupSettingsRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<GroupSettingsRouteArgs>();
      return _i16.GroupSettingsPage(key: args.key, documentId: args.documentId);
    },
  );
}

class GroupSettingsRouteArgs {
  const GroupSettingsRouteArgs({this.key, required this.documentId});

  final _i61.Key? key;

  final String documentId;

  @override
  String toString() {
    return 'GroupSettingsRouteArgs{key: $key, documentId: $documentId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! GroupSettingsRouteArgs) return false;
    return key == other.key && documentId == other.documentId;
  }

  @override
  int get hashCode => key.hashCode ^ documentId.hashCode;
}

/// generated route for
/// [_i17.GroupsNavigationPage]
class GroupsNavigationRoute extends _i60.PageRouteInfo<void> {
  const GroupsNavigationRoute({List<_i60.PageRouteInfo>? children})
    : super(GroupsNavigationRoute.name, initialChildren: children);

  static const String name = 'GroupsNavigationRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i17.GroupsNavigationPage();
    },
  );
}

/// generated route for
/// [_i18.GroupsOverviewPage]
class GroupsOverviewRoute extends _i60.PageRouteInfo<void> {
  const GroupsOverviewRoute({List<_i60.PageRouteInfo>? children})
    : super(GroupsOverviewRoute.name, initialChildren: children);

  static const String name = 'GroupsOverviewRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i18.GroupsOverviewPage();
    },
  );
}

/// generated route for
/// [_i19.HelpNavigationPage]
class HelpNavigationRoute extends _i60.PageRouteInfo<void> {
  const HelpNavigationRoute({List<_i60.PageRouteInfo>? children})
    : super(HelpNavigationRoute.name, initialChildren: children);

  static const String name = 'HelpNavigationRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i19.HelpNavigationPage();
    },
  );
}

/// generated route for
/// [_i20.HelpPage]
class HelpRoute extends _i60.PageRouteInfo<void> {
  const HelpRoute({List<_i60.PageRouteInfo>? children})
    : super(HelpRoute.name, initialChildren: children);

  static const String name = 'HelpRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i20.HelpPage();
    },
  );
}

/// generated route for
/// [_i21.HomeLoggedOutPage]
class HomeLoggedOutRoute extends _i60.PageRouteInfo<void> {
  const HomeLoggedOutRoute({List<_i60.PageRouteInfo>? children})
    : super(HomeLoggedOutRoute.name, initialChildren: children);

  static const String name = 'HomeLoggedOutRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i21.HomeLoggedOutPage();
    },
  );
}

/// generated route for
/// [_i22.HomeNavigationPage]
class HomeNavigationRoute extends _i60.PageRouteInfo<void> {
  const HomeNavigationRoute({List<_i60.PageRouteInfo>? children})
    : super(HomeNavigationRoute.name, initialChildren: children);

  static const String name = 'HomeNavigationRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i22.HomeNavigationPage();
    },
  );
}

/// generated route for
/// [_i23.HomeOverviewPage]
class HomeOverviewRoute extends _i60.PageRouteInfo<void> {
  const HomeOverviewRoute({List<_i60.PageRouteInfo>? children})
    : super(HomeOverviewRoute.name, initialChildren: children);

  static const String name = 'HomeOverviewRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i23.HomeOverviewPage();
    },
  );
}

/// generated route for
/// [_i24.ImprintPage]
class ImprintRoute extends _i60.PageRouteInfo<void> {
  const ImprintRoute({List<_i60.PageRouteInfo>? children})
    : super(ImprintRoute.name, initialChildren: children);

  static const String name = 'ImprintRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i24.ImprintPage();
    },
  );
}

/// generated route for
/// [_i25.LeaderboardsPage]
class LeaderboardsRoute extends _i60.PageRouteInfo<void> {
  const LeaderboardsRoute({List<_i60.PageRouteInfo>? children})
    : super(LeaderboardsRoute.name, initialChildren: children);

  static const String name = 'LeaderboardsRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i25.LeaderboardsPage();
    },
  );
}

/// generated route for
/// [_i26.LoginPage]
class LoginRoute extends _i60.PageRouteInfo<void> {
  const LoginRoute({List<_i60.PageRouteInfo>? children})
    : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i26.LoginPage();
    },
  );
}

/// generated route for
/// [_i27.MainPage]
class MainRoute extends _i60.PageRouteInfo<void> {
  const MainRoute({List<_i60.PageRouteInfo>? children})
    : super(MainRoute.name, initialChildren: children);

  static const String name = 'MainRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i27.MainPage();
    },
  );
}

/// generated route for
/// [_i28.MissingTenantPage]
class MissingTenantRoute extends _i60.PageRouteInfo<void> {
  const MissingTenantRoute({List<_i60.PageRouteInfo>? children})
    : super(MissingTenantRoute.name, initialChildren: children);

  static const String name = 'MissingTenantRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i28.MissingTenantPage();
    },
  );
}

/// generated route for
/// [_i29.NewsCreatePage]
class NewsCreateRoute extends _i60.PageRouteInfo<void> {
  const NewsCreateRoute({List<_i60.PageRouteInfo>? children})
    : super(NewsCreateRoute.name, initialChildren: children);

  static const String name = 'NewsCreateRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i29.NewsCreatePage();
    },
  );
}

/// generated route for
/// [_i30.NewsDetailPage]
class NewsDetailRoute extends _i60.PageRouteInfo<NewsDetailRouteArgs> {
  NewsDetailRoute({
    _i61.Key? key,
    required _i64.NewsEntry newsEntry,
    List<_i60.PageRouteInfo>? children,
  }) : super(
         NewsDetailRoute.name,
         args: NewsDetailRouteArgs(key: key, newsEntry: newsEntry),
         initialChildren: children,
       );

  static const String name = 'NewsDetailRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NewsDetailRouteArgs>();
      return _i30.NewsDetailPage(key: args.key, newsEntry: args.newsEntry);
    },
  );
}

class NewsDetailRouteArgs {
  const NewsDetailRouteArgs({this.key, required this.newsEntry});

  final _i61.Key? key;

  final _i64.NewsEntry newsEntry;

  @override
  String toString() {
    return 'NewsDetailRouteArgs{key: $key, newsEntry: $newsEntry}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NewsDetailRouteArgs) return false;
    return key == other.key && newsEntry == other.newsEntry;
  }

  @override
  int get hashCode => key.hashCode ^ newsEntry.hashCode;
}

/// generated route for
/// [_i31.NewsLoggedOutPage]
class NewsLoggedOutRoute extends _i60.PageRouteInfo<void> {
  const NewsLoggedOutRoute({List<_i60.PageRouteInfo>? children})
    : super(NewsLoggedOutRoute.name, initialChildren: children);

  static const String name = 'NewsLoggedOutRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i31.NewsLoggedOutPage();
    },
  );
}

/// generated route for
/// [_i32.NewsNavigationPage]
class NewsNavigationRoute extends _i60.PageRouteInfo<void> {
  const NewsNavigationRoute({List<_i60.PageRouteInfo>? children})
    : super(NewsNavigationRoute.name, initialChildren: children);

  static const String name = 'NewsNavigationRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i32.NewsNavigationPage();
    },
  );
}

/// generated route for
/// [_i33.NewsOverviewPage]
class NewsOverviewRoute extends _i60.PageRouteInfo<void> {
  const NewsOverviewRoute({List<_i60.PageRouteInfo>? children})
    : super(NewsOverviewRoute.name, initialChildren: children);

  static const String name = 'NewsOverviewRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i33.NewsOverviewPage();
    },
  );
}

/// generated route for
/// [_i34.NotificationDetailHandlerPage]
class NotificationDetailHandlerRoute
    extends _i60.PageRouteInfo<NotificationDetailHandlerRouteArgs> {
  NotificationDetailHandlerRoute({
    _i61.Key? key,
    required _i65.NotificationType type,
    required String contentId,
    List<_i60.PageRouteInfo>? children,
  }) : super(
         NotificationDetailHandlerRoute.name,
         args: NotificationDetailHandlerRouteArgs(
           key: key,
           type: type,
           contentId: contentId,
         ),
         initialChildren: children,
       );

  static const String name = 'NotificationDetailHandlerRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NotificationDetailHandlerRouteArgs>();
      return _i34.NotificationDetailHandlerPage(
        key: args.key,
        type: args.type,
        contentId: args.contentId,
      );
    },
  );
}

class NotificationDetailHandlerRouteArgs {
  const NotificationDetailHandlerRouteArgs({
    this.key,
    required this.type,
    required this.contentId,
  });

  final _i61.Key? key;

  final _i65.NotificationType type;

  final String contentId;

  @override
  String toString() {
    return 'NotificationDetailHandlerRouteArgs{key: $key, type: $type, contentId: $contentId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NotificationDetailHandlerRouteArgs) return false;
    return key == other.key &&
        type == other.type &&
        contentId == other.contentId;
  }

  @override
  int get hashCode => key.hashCode ^ type.hashCode ^ contentId.hashCode;
}

/// generated route for
/// [_i35.PrivacyPage]
class PrivacyRoute extends _i60.PageRouteInfo<void> {
  const PrivacyRoute({List<_i60.PageRouteInfo>? children})
    : super(PrivacyRoute.name, initialChildren: children);

  static const String name = 'PrivacyRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i35.PrivacyPage();
    },
  );
}

/// generated route for
/// [_i36.ProfileNavigationPage]
class ProfileNavigationRoute extends _i60.PageRouteInfo<void> {
  const ProfileNavigationRoute({List<_i60.PageRouteInfo>? children})
    : super(ProfileNavigationRoute.name, initialChildren: children);

  static const String name = 'ProfileNavigationRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i36.ProfileNavigationPage();
    },
  );
}

/// generated route for
/// [_i37.ProfilePage]
class ProfileRoute extends _i60.PageRouteInfo<void> {
  const ProfileRoute({List<_i60.PageRouteInfo>? children})
    : super(ProfileRoute.name, initialChildren: children);

  static const String name = 'ProfileRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i37.ProfilePage();
    },
  );
}

/// generated route for
/// [_i38.ProfileSettingsAboutPage]
class ProfileSettingsAboutRoute extends _i60.PageRouteInfo<void> {
  const ProfileSettingsAboutRoute({List<_i60.PageRouteInfo>? children})
    : super(ProfileSettingsAboutRoute.name, initialChildren: children);

  static const String name = 'ProfileSettingsAboutRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i38.ProfileSettingsAboutPage();
    },
  );
}

/// generated route for
/// [_i39.ProfileSettingsAddressPage]
class ProfileSettingsAddressRoute extends _i60.PageRouteInfo<void> {
  const ProfileSettingsAddressRoute({List<_i60.PageRouteInfo>? children})
    : super(ProfileSettingsAddressRoute.name, initialChildren: children);

  static const String name = 'ProfileSettingsAddressRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i39.ProfileSettingsAddressPage();
    },
  );
}

/// generated route for
/// [_i40.ProfileSettingsBackgroundPage]
class ProfileSettingsBackgroundRoute extends _i60.PageRouteInfo<void> {
  const ProfileSettingsBackgroundRoute({List<_i60.PageRouteInfo>? children})
    : super(ProfileSettingsBackgroundRoute.name, initialChildren: children);

  static const String name = 'ProfileSettingsBackgroundRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i40.ProfileSettingsBackgroundPage();
    },
  );
}

/// generated route for
/// [_i41.ProfileSettingsDesignPage]
class ProfileSettingsDesignRoute extends _i60.PageRouteInfo<void> {
  const ProfileSettingsDesignRoute({List<_i60.PageRouteInfo>? children})
    : super(ProfileSettingsDesignRoute.name, initialChildren: children);

  static const String name = 'ProfileSettingsDesignRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i41.ProfileSettingsDesignPage();
    },
  );
}

/// generated route for
/// [_i42.ProfileSettingsNotificationsPage]
class ProfileSettingsNotificationsRoute extends _i60.PageRouteInfo<void> {
  const ProfileSettingsNotificationsRoute({List<_i60.PageRouteInfo>? children})
    : super(ProfileSettingsNotificationsRoute.name, initialChildren: children);

  static const String name = 'ProfileSettingsNotificationsRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i42.ProfileSettingsNotificationsPage();
    },
  );
}

/// generated route for
/// [_i43.ProfileSettingsPage]
class ProfileSettingsRoute extends _i60.PageRouteInfo<void> {
  const ProfileSettingsRoute({List<_i60.PageRouteInfo>? children})
    : super(ProfileSettingsRoute.name, initialChildren: children);

  static const String name = 'ProfileSettingsRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i43.ProfileSettingsPage();
    },
  );
}

/// generated route for
/// [_i44.ProfileSettingsReportPage]
class ProfileSettingsReportRoute extends _i60.PageRouteInfo<void> {
  const ProfileSettingsReportRoute({List<_i60.PageRouteInfo>? children})
    : super(ProfileSettingsReportRoute.name, initialChildren: children);

  static const String name = 'ProfileSettingsReportRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i44.ProfileSettingsReportPage();
    },
  );
}

/// generated route for
/// [_i45.ProfileSettingsServicePage]
class ProfileSettingsServiceRoute extends _i60.PageRouteInfo<void> {
  const ProfileSettingsServiceRoute({List<_i60.PageRouteInfo>? children})
    : super(ProfileSettingsServiceRoute.name, initialChildren: children);

  static const String name = 'ProfileSettingsServiceRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i45.ProfileSettingsServicePage();
    },
  );
}

/// generated route for
/// [_i46.ProfileSettingsThemePage]
class ProfileSettingsThemeRoute extends _i60.PageRouteInfo<void> {
  const ProfileSettingsThemeRoute({List<_i60.PageRouteInfo>? children})
    : super(ProfileSettingsThemeRoute.name, initialChildren: children);

  static const String name = 'ProfileSettingsThemeRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i46.ProfileSettingsThemePage();
    },
  );
}

/// generated route for
/// [_i47.ProfileSettingsUserPage]
class ProfileSettingsUserRoute extends _i60.PageRouteInfo<void> {
  const ProfileSettingsUserRoute({List<_i60.PageRouteInfo>? children})
    : super(ProfileSettingsUserRoute.name, initialChildren: children);

  static const String name = 'ProfileSettingsUserRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i47.ProfileSettingsUserPage();
    },
  );
}

/// generated route for
/// [_i48.QrScannerPage]
class QrScannerRoute extends _i60.PageRouteInfo<void> {
  const QrScannerRoute({List<_i60.PageRouteInfo>? children})
    : super(QrScannerRoute.name, initialChildren: children);

  static const String name = 'QrScannerRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i48.QrScannerPage();
    },
  );
}

/// generated route for
/// [_i49.RegisterPage]
class RegisterRoute extends _i60.PageRouteInfo<void> {
  const RegisterRoute({List<_i60.PageRouteInfo>? children})
    : super(RegisterRoute.name, initialChildren: children);

  static const String name = 'RegisterRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i49.RegisterPage();
    },
  );
}

/// generated route for
/// [_i50.RegisterSuccessPage]
class RegisterSuccessRoute extends _i60.PageRouteInfo<void> {
  const RegisterSuccessRoute({List<_i60.PageRouteInfo>? children})
    : super(RegisterSuccessRoute.name, initialChildren: children);

  static const String name = 'RegisterSuccessRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i50.RegisterSuccessPage();
    },
  );
}

/// generated route for
/// [_i51.ShortsFeedPage]
class ShortsFeedRoute extends _i60.PageRouteInfo<ShortsFeedRouteArgs> {
  ShortsFeedRoute({
    _i61.Key? key,
    String? initialShortsId,
    int? initialIndex,
    List<_i60.PageRouteInfo>? children,
  }) : super(
         ShortsFeedRoute.name,
         args: ShortsFeedRouteArgs(
           key: key,
           initialShortsId: initialShortsId,
           initialIndex: initialIndex,
         ),
         initialChildren: children,
       );

  static const String name = 'ShortsFeedRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ShortsFeedRouteArgs>(
        orElse: () => const ShortsFeedRouteArgs(),
      );
      return _i51.ShortsFeedPage(
        key: args.key,
        initialShortsId: args.initialShortsId,
        initialIndex: args.initialIndex,
      );
    },
  );
}

class ShortsFeedRouteArgs {
  const ShortsFeedRouteArgs({
    this.key,
    this.initialShortsId,
    this.initialIndex,
  });

  final _i61.Key? key;

  final String? initialShortsId;

  final int? initialIndex;

  @override
  String toString() {
    return 'ShortsFeedRouteArgs{key: $key, initialShortsId: $initialShortsId, initialIndex: $initialIndex}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ShortsFeedRouteArgs) return false;
    return key == other.key &&
        initialShortsId == other.initialShortsId &&
        initialIndex == other.initialIndex;
  }

  @override
  int get hashCode =>
      key.hashCode ^ initialShortsId.hashCode ^ initialIndex.hashCode;
}

/// generated route for
/// [_i52.SurveyCreatePage]
class SurveyCreateRoute extends _i60.PageRouteInfo<void> {
  const SurveyCreateRoute({List<_i60.PageRouteInfo>? children})
    : super(SurveyCreateRoute.name, initialChildren: children);

  static const String name = 'SurveyCreateRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i52.SurveyCreatePage();
    },
  );
}

/// generated route for
/// [_i53.SurveysLoggedOutPage]
class SurveysLoggedOutRoute extends _i60.PageRouteInfo<void> {
  const SurveysLoggedOutRoute({List<_i60.PageRouteInfo>? children})
    : super(SurveysLoggedOutRoute.name, initialChildren: children);

  static const String name = 'SurveysLoggedOutRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i53.SurveysLoggedOutPage();
    },
  );
}

/// generated route for
/// [_i54.SurveysNavigationPage]
class SurveysNavigationRoute extends _i60.PageRouteInfo<void> {
  const SurveysNavigationRoute({List<_i60.PageRouteInfo>? children})
    : super(SurveysNavigationRoute.name, initialChildren: children);

  static const String name = 'SurveysNavigationRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i54.SurveysNavigationPage();
    },
  );
}

/// generated route for
/// [_i55.SurveysOverviewPage]
class SurveysOverviewRoute extends _i60.PageRouteInfo<void> {
  const SurveysOverviewRoute({List<_i60.PageRouteInfo>? children})
    : super(SurveysOverviewRoute.name, initialChildren: children);

  static const String name = 'SurveysOverviewRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i55.SurveysOverviewPage();
    },
  );
}

/// generated route for
/// [_i56.TenantSelectionPage]
class TenantSelectionRoute extends _i60.PageRouteInfo<void> {
  const TenantSelectionRoute({List<_i60.PageRouteInfo>? children})
    : super(TenantSelectionRoute.name, initialChildren: children);

  static const String name = 'TenantSelectionRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i56.TenantSelectionPage();
    },
  );
}

/// generated route for
/// [_i57.TenantSuggestionPage]
class TenantSuggestionRoute extends _i60.PageRouteInfo<void> {
  const TenantSuggestionRoute({List<_i60.PageRouteInfo>? children})
    : super(TenantSuggestionRoute.name, initialChildren: children);

  static const String name = 'TenantSuggestionRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i57.TenantSuggestionPage();
    },
  );
}

/// generated route for
/// [_i58.TermsPage]
class TermsRoute extends _i60.PageRouteInfo<void> {
  const TermsRoute({List<_i60.PageRouteInfo>? children})
    : super(TermsRoute.name, initialChildren: children);

  static const String name = 'TermsRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i58.TermsPage();
    },
  );
}

/// generated route for
/// [_i59.VerificationPage]
class VerificationRoute extends _i60.PageRouteInfo<void> {
  const VerificationRoute({List<_i60.PageRouteInfo>? children})
    : super(VerificationRoute.name, initialChildren: children);

  static const String name = 'VerificationRoute';

  static _i60.PageInfo page = _i60.PageInfo(
    name,
    builder: (data) {
      return const _i59.VerificationPage();
    },
  );
}
