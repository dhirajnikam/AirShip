/// Update strategy that determines when updates are installed
enum UpdateStrategy {
  /// Download and install updates immediately when detected
  immediate,

  /// Download updates in background, install on next app launch
  onNextLaunch,

  /// Only check and install updates when manually triggered
  manual,
}
