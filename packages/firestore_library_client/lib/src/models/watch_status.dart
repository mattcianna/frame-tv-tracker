/// {@template watch_status}
/// Represents the user's tracking status for a TV or anime series.
/// {@endtemplate}
enum WatchStatus {
  /// Currently watching the series.
  watching('Watching'),

  /// Planning to watch the series in the future.
  planToWatch('Plan to Watch'),

  /// Finished watching all available episodes.
  completed('Completed'),

  /// Paused watching the series.
  onHold('On Hold'),

  /// Abandoned watching the series.
  dropped('Dropped');

  /// {@macro watch_status}
  new(this.firestoreValue);

  /// The raw string value stored in Cloud Firestore.
  final String firestoreValue;

  /// Parses a [WatchStatus] from its Firestore string representation.
  ///
  /// Falls back to [WatchStatus.planToWatch] if [value] is unrecognized.
  static WatchStatus fromFirestore(String? value) {
    return WatchStatus.values.firstWhere(
      (status) => status.firestoreValue == value,
      orElse: () => WatchStatus.planToWatch,
    );
  }
}
