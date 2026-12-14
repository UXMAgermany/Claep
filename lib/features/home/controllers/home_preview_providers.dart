import 'package:claep/features/events/controllers/events_provider.dart';
import 'package:claep/features/news/controllers/news_provider.dart';

// Tabs mutate the singleton list providers with category/group filters, which
// would leak into the Home previews under a generic header. Give the previews
// their own always-unfiltered instances by reusing the keyed list families
// with the "no filter" key. Surveys are omitted on purpose: the surveys tab
// filters client-side, so its singleton is never filtered.
final homeNewsPreviewProvider = newsListByCategoryProvider(null);
final homeEventsPreviewProvider = eventsListByCategoryProvider(null);
