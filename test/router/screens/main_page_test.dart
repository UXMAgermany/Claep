import 'package:flutter_test/flutter_test.dart';
import 'package:claep/features/tenant/models/tenant_config.dart';
import 'package:claep/features/tenant/models/tenant_features.dart';
import 'package:claep/router/controllers/app_router.gr.dart';
import 'package:claep/router/models/navigation_entry.dart';
import 'package:claep/router/screens/main_page.dart';

void main() {
  group('shouldShowMainAppBar', () {
    const tabRoots = [
      HomeOverviewRoute.name,
      NewsOverviewRoute.name,
      EventsOverviewRoute.name,
      SurveysOverviewRoute.name,
      AchievementsLandingRoute.name,
      GroupsOverviewRoute.name,
      HelpRoute.name,
      ProfileRoute.name,
    ];

    test('tab-root routes always show the AppBar, even with canPop', () {
      for (final route in tabRoots) {
        expect(shouldShowMainAppBar(route, canPop: false), isTrue,
            reason: '$route (canPop=false)');
        expect(shouldShowMainAppBar(route, canPop: true), isTrue,
            reason: '$route (canPop=true)');
      }
    });

    test('logged-out content routes always show the AppBar', () {
      for (final route in [
        HomeLoggedOutRoute.name,
        NewsLoggedOutRoute.name,
        EventsLoggedOutRoute.name,
        SurveysLoggedOutRoute.name,
      ]) {
        expect(shouldShowMainAppBar(route, canPop: true), isTrue,
            reason: route);
      }
    });

    test('titled sub-routes (login/register) show the AppBar with canPop', () {
      expect(shouldShowMainAppBar(LoginRoute.name, canPop: true), isTrue);
      expect(shouldShowMainAppBar(RegisterRoute.name, canPop: true), isTrue);
    });

    test('pushed detail routes bring their own AppBar → central one hidden',
        () {
      expect(shouldShowMainAppBar(NewsDetailRoute.name, canPop: true), isFalse);
      expect(
          shouldShowMainAppBar(EventDetailRoute.name, canPop: true), isFalse);
    });

    test('non-whitelisted route falls back to canPop', () {
      expect(shouldShowMainAppBar('SomeUnknownRoute', canPop: false), isTrue);
      expect(shouldShowMainAppBar('SomeUnknownRoute', canPop: true), isFalse);
      expect(shouldShowMainAppBar(null, canPop: false), isTrue);
    });
  });

  group('featureOf', () {
    test('Bereichs-Tabs hängen an ihrem Feature', () {
      expect(featureOf(NavigationElement.news), TenantFeature.news);
      expect(featureOf(NavigationElement.events), TenantFeature.events);
      expect(featureOf(NavigationElement.surveys), TenantFeature.surveys);
      expect(
        featureOf(NavigationElement.achievements),
        TenantFeature.achievements,
      );
      expect(featureOf(NavigationElement.groups), TenantFeature.groups);
    });

    test('Home, Hilfen und Profil hängen an keinem Feature', () {
      expect(featureOf(NavigationElement.home), isNull);
      expect(featureOf(NavigationElement.help), isNull);
      expect(featureOf(NavigationElement.profile), isNull);
    });
  });

  group('isDestinationVisible', () {
    const onlyNews = TenantFeatures({TenantFeature.news});

    test('zeigt Tabs mit aktivem Feature und Tabs ohne Feature', () {
      expect(isDestinationVisible(NavigationElement.news, onlyNews), isTrue);
      expect(isDestinationVisible(NavigationElement.home, onlyNews), isTrue);
      expect(isDestinationVisible(NavigationElement.profile, onlyNews), isTrue);
      expect(isDestinationVisible(NavigationElement.help, onlyNews), isTrue);
    });

    test('blendet Tabs mit abgeschaltetem Feature aus', () {
      expect(isDestinationVisible(NavigationElement.groups, onlyNews), isFalse);
      expect(
        isDestinationVisible(NavigationElement.achievements, onlyNews),
        isFalse,
      );
    });
  });
}
