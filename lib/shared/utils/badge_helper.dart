/// Age after which a post can never show the "Neu!" badge again. Seen-id pruning
/// keys off this window (see SeenPostsNotifier), so both must stay in sync.
const int kNewBadgeWindowDays = 7;

/// Determines whether a post should show the "Neu!" badge.
///
/// Returns false if:
/// - Seen posts haven't loaded yet (initial frame)
/// - The user is not authenticated yet (no first-login cutoff recorded)
/// - The post was created before the user's first login on this device
/// - The post is older than [kNewBadgeWindowDays]
/// - The post has already been seen
bool isNewPost({
  required String documentId,
  required DateTime createdAt,
  required Set<String> seenPosts,
  required bool isLoaded,
  required DateTime? firstLoginAt,
}) {
  if (!isLoaded) return false;
  if (firstLoginAt == null) return false;
  if (createdAt.isBefore(firstLoginAt)) return false;
  if (DateTime.now().difference(createdAt).inDays > kNewBadgeWindowDays) {
    return false;
  }
  return !seenPosts.contains(documentId);
}
