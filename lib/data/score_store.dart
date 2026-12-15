// Keeps the best score for each category while the app is open.

class ScoreStore {
  static final Map<String, int> _best = {};

  static int? bestFor(String categoryName) => _best[categoryName];

  /// Saves the score. Returns true if it is a new best for this category.
  static bool submit(String categoryName, int score) {
    final old = _best[categoryName];
    if (old == null || score > old) {
      _best[categoryName] = score;
      return true;
    }
    return false;
  }
}
