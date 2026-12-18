/// Desktop sizes of the admin screens, read from the Figma page "Screens: admin" (frames
/// A04 to A05, 1440 × 900). They are not in `branding/tokens.json`, which has phone sizes
/// only, so they live here and nowhere else: a screen file never holds a raw size. Colours,
/// spacing, radii and type still come from the tokens.
abstract final class AdminLayoutSizes {
  /// The left sidebar (frame A04, component AdminSidebar).
  static const sidebarWidth = 240.0;

  /// One sidebar item: icon, label and, on Queue, the count.
  static const sidebarItemHeight = 48.0;

  /// The size of the logo word in the sidebar, and the gap under the logo.
  static const sidebarLogoWord = 22.0;
  static const sidebarLogoGap = 38.0;

  /// The round count on the Queue item.
  static const sidebarBadge = 24.0;

  /// Header row and minimum row height of the queue table.
  static const tableHeaderHeight = 50.0;
  static const tableRowMinHeight = 76.0;

  /// Room at the end of each table row. Figma keeps it for the chevron that opens a case,
  /// which comes with the case page (A06); the space stays so the columns do not move then.
  static const tableTrailingSpace = 24.0;

  /// Column shares of the queue table, waiting list: the Figma column widths at 1440.
  static const queueColumnFlex = [304, 240, 140, 180, 120];

  /// Column shares of the resolved table (A04b), from the same frame.
  static const resolvedColumnFlex = [248, 200, 120, 140, 140, 120];

  /// How much of its column each loading bar fills (A04c).
  static const skeletonBarFactors = [0.4, 0.9, 0.7, 0.8, 0.8, 0.8];
  static const skeletonBarHeight = 16.0;
  static const skeletonRows = 4;

  /// The empty card (A05) and its icon tile.
  static const emptyCardHeight = 420.0;
  static const emptyIconTile = 52.0;

  /// The error card and its button (A04d).
  static const errorCardMaxWidth = 560.0;
  static const retryButtonWidth = 200.0;
}
