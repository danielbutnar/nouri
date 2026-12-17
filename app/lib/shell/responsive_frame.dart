// The app on wider screens (0002 "Platforms"; phase 7). Design A is a phone
// design, so every screen keeps its phone composition and the frame around
// it changes with the window:
//
//   phone   (< 600 px):   as designed: full width, tab bar at the bottom.
//   tablet  (600-1023):   a navigation rail on the left (the four tabs and
//                         the paprika Add button), the screen in a centred
//                         column up to [NouriLayout.tabletColumn] wide.
//   desktop (>= 1024):    a sidebar with the wordmark, Add a meal and the
//                         four tabs; the screen in a centred page column up
//                         to [NouriLayout.desktopColumn] wide, edged with
//                         the mockup's rule colour like a printed page.
//
// Screens see the column as their whole window (MediaQuery size), so they
// lay out exactly as on a phone of that width. Setup and the emergency
// screen get the column without navigation: there is nowhere else to go
// until they are done (0003 part 2).
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design/design.dart';
import '../router.dart';

enum NouriLayoutSize { phone, tablet, desktop }

/// The frame's choices, for screens and the tab shell.
class NouriLayout extends InheritedWidget {
  const NouriLayout({super.key, required this.size, required this.sideNavigation, required super.child});

  /// Narrowest tablet window; below it the app is the phone design.
  static const double tabletFrom = 600;

  /// Narrowest desktop window.
  static const double desktopFrom = 1024;

  /// The screen column's widest on a tablet and on a desktop.
  static const double tabletColumn = 600;
  static const double desktopColumn = 640;

  /// The navigation rail's width (tablet) and the sidebar's (desktop).
  static const double railWidth = 96;
  static const double sidebarWidth = 248;

  static NouriLayoutSize sizeFor(double width) => width < tabletFrom
      ? NouriLayoutSize.phone
      : width < desktopFrom
      ? NouriLayoutSize.tablet
      : NouriLayoutSize.desktop;

  final NouriLayoutSize size;

  /// Whether navigation sits at the side, so the tab shell leaves out its
  /// bottom bar.
  final bool sideNavigation;

  /// The frame around [context], or the phone frame when there is none
  /// (tests that pump a single screen).
  static NouriLayout? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<NouriLayout>();

  static bool sideNavigationOf(BuildContext context) => maybeOf(context)?.sideNavigation ?? false;

  @override
  bool updateShouldNotify(NouriLayout oldWidget) =>
      size != oldWidget.size || sideNavigation != oldWidget.sideNavigation;
}

/// Whether [path] is a screen shown without navigation around it.
bool _standalone(String path) => path.startsWith('/setup/') || path == Routes.emergency;

/// The address of the page on top: a page pushed over a tab (the emergency
/// screen after a red flag in chat, a recipe, Reminders) is an imperative
/// match, and the list's own uri still names the page under it.
String _topPath(RouteMatchList configuration) {
  if (configuration.isEmpty) return '';
  final last = configuration.last;
  return last is ImperativeRouteMatch ? last.matches.uri.path : configuration.uri.path;
}

/// The tab [path] belongs to, or null for a page of its own.
int? _tabOf(String path) {
  for (var i = 0; i < Routes.tabs.length; i++) {
    final tab = Routes.tabs[i];
    if (path == tab || path.startsWith('$tab/')) return i;
  }
  return null;
}

/// Wraps the router's [child] (MaterialApp.builder) in the frame for the
/// window's width.
class ResponsiveFrame extends StatefulWidget {
  const ResponsiveFrame({
    super.key,
    required this.router,
    required this.child,
    required this.tabs,
    required this.addLabel,
    required this.navigationLabel,
    required this.setupComplete,
    this.emergencyHold = false,
  });

  final GoRouter router;
  final Widget child;
  final List<NouriTabItem> tabs;
  final String addLabel;

  /// What a screen reader calls the rail or sidebar.
  final String navigationLabel;

  /// Whether first-run setup is finished. Until it is, there is no
  /// navigation, also on the food pages setup opens (0003 part 2: setup
  /// first, nowhere else to go).
  final bool setupComplete;

  /// An emergency holds (0003 part 2): the emergency screen is the only
  /// page, so there is no navigation around it on any width, as on a phone.
  final bool emergencyHold;

  @override
  State<ResponsiveFrame> createState() => _ResponsiveFrameState();
}

class _ResponsiveFrameState extends State<ResponsiveFrame> {
  /// Keeps the screens' state (the router, its pages, text being typed)
  /// when the window crosses a breakpoint and the frame around them changes.
  final _content = GlobalKey(debugLabel: 'content');

  /// Whether the first frame has been laid out. The web can report a
  /// window focus change before it; Flutter then sorts every focusable
  /// widget by position, which needs a layout, so the navigation (the only
  /// focusables besides the page) comes in from the second frame.
  bool _firstFrameDone = false;

  /// Holds the rail's or sidebar's controls, so Tab can start there.
  final _navigationFocus = FocusNode(debugLabel: 'Navigation', canRequestFocus: false, skipTraversal: true);

  @override
  void initState() {
    super.initState();
    widget.router.routerDelegate.addListener(_onNavigated);
    FocusManager.instance.addListener(_onFocusChanged);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _firstFrameDone = true);
    });
  }

  @override
  void didUpdateWidget(ResponsiveFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.router != widget.router) {
      oldWidget.router.routerDelegate.removeListener(_onNavigated);
      widget.router.routerDelegate.addListener(_onNavigated);
    }
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_onNavigated);
    FocusManager.instance.removeListener(_onFocusChanged);
    _navigationFocus.dispose();
    super.dispose();
  }

  /// The router can report a new page while the tree is building (its
  /// first page); the frame then follows after that frame.
  void _onNavigated() {
    if (!mounted) return;
    final primary = FocusManager.instance.primaryFocus;
    _choseInNavigation = primary != null && primary.ancestors.contains(_navigationFocus);
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else {
      setState(() {});
    }
  }

  /// MaterialApp wraps the router in a focus scope ("Navigator Scope")
  /// that keeps Tab in a closed loop, so the keyboard could never leave the
  /// page for the navigation beside it. Past the page's last control, Tab
  /// goes on to the enclosing scope instead, which holds the navigation too.
  void _letTabLeaveThePage() {
    final navigatorContext = widget.router.routerDelegate.navigatorKey.currentContext;
    if (navigatorContext == null) return;
    FocusScope.of(navigatorContext).traversalEdgeBehavior = TraversalEdgeBehavior.parentScope;
  }

  /// Tab order on a tablet and a desktop follows the reading order (WCAG
  /// 2.4.3): the navigation on the left (Add, then the four tabs), then
  /// the page, then round again.
  /// - A page that has just opened has focus on its route, not on a
  ///   control, and Flutter would start Tab inside the page; so the first
  ///   Tab from there goes to the navigation's first control instead, as a
  ///   web page starts at its top. Not when the person just chose that page
  ///   in the navigation: then Tab goes on into the page they chose.
  /// - Shift+Tab from there still goes to the page's last control, the end
  ///   of the same loop.
  /// - A sheet or dialog keeps Tab in a closed loop (WCAG 2.4.3; the page's
  ///   routes let Tab leave for the navigation, see [_letTabLeaveThePage],
  ///   and a popup would inherit that). With one open, or with focus on a
  ///   page under one (a sheet opened by its address), Tab never jumps to
  ///   the navigation behind it.
  ///
  /// No "Skip to content" control (WCAG 2.4.1): the navigation is five
  /// stops, Shift+Tab reaches the page's end at once, and screen readers
  /// get the navigation as a labelled group and each page's title as a
  /// heading. A skip control would need its own route-aware focus logic
  /// for a gain of four key presses; revisit if the navigation grows.
  KeyEventResult _onTab(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent || event.logicalKey != LogicalKeyboardKey.tab) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed || keyboard.isAltPressed || keyboard.isMetaPressed) return KeyEventResult.ignored;
    final primary = FocusManager.instance.primaryFocus;
    final context = primary?.context;
    if (primary == null || context == null) return KeyEventResult.ignored;
    final routes = _routesAround(context);
    for (final route in routes) {
      if (route is PopupRoute) {
        // The popup's own scope: the outermost focus scope still in it.
        FocusScopeNode? scope;
        for (final node in [primary, ...primary.ancestors]) {
          final at = node.context;
          if (node is FocusScopeNode && at != null && ModalRoute.of(at) == route) scope = node;
        }
        scope?.traversalEdgeBehavior = TraversalEdgeBehavior.closedLoop;
        return KeyEventResult.ignored;
      }
    }
    // Focus on a page under a sheet (one opened by its address, as on a
    // reload, leaves focus on the page): Tab goes into the sheet.
    if (routes.any((route) => !route.isCurrent)) {
      final popup = _openPopupScope();
      if (popup == null) return KeyEventResult.ignored;
      (popup.traversalDescendants.firstOrNull ?? popup).requestFocus();
      return KeyEventResult.handled;
    }
    if (keyboard.isShiftPressed || primary is! FocusScopeNode || _choseInNavigation) return KeyEventResult.ignored;
    final first = _navigationFocus.traversalDescendants.firstOrNull;
    if (first == null) return KeyEventResult.ignored;
    first.requestFocus();
    return KeyEventResult.handled;
  }

  /// The routes [context] is in, innermost first: its own, then the one
  /// holding its navigator (a tab's page sits in its branch's navigator,
  /// inside the shell's page in the root navigator, where sheets open).
  static List<ModalRoute<Object?>> _routesAround(BuildContext context) {
    final routes = <ModalRoute<Object?>>[];
    BuildContext? at = context;
    while (at != null && at.mounted) {
      final route = ModalRoute.of(at);
      if (route == null || routes.contains(route)) break;
      routes.add(route);
      at = route.navigator?.context;
    }
    return routes;
  }

  /// The focus scope of the sheet or dialog open on top, if there is one:
  /// the outermost scope of a current popup route.
  static FocusScopeNode? _openPopupScope() {
    for (final node in FocusManager.instance.rootScope.descendants) {
      final at = node.context;
      if (node is! FocusScopeNode || at == null || !at.mounted) continue;
      final route = ModalRoute.of(at);
      if (route is! PopupRoute || !route.isCurrent) continue;
      final outer = node.enclosingScope?.context;
      if (outer != null && outer.mounted && ModalRoute.of(outer) == route) continue;
      return node;
    }
    return null;
  }

  /// Whether the page now open was chosen in the navigation by keyboard:
  /// the last control focused was there when it opened.
  bool _choseInNavigation = false;

  void _onFocusChanged() {
    final primary = FocusManager.instance.primaryFocus;
    if (primary == null || primary is FocusScopeNode) return;
    _choseInNavigation = primary.ancestors.contains(_navigationFocus);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final size = NouriLayout.sizeFor(media.size.width);
    if (size == NouriLayoutSize.phone) {
      return NouriLayout(
        size: size,
        sideNavigation: false,
        child: KeyedSubtree(key: _content, child: widget.child),
      );
    }
    final router = widget.router;
    final configuration = router.routerDelegate.currentConfiguration;
    final path = _topPath(configuration);
    // Before the first page is known, no navigation: showing it and then
    // taking it away for setup would leave its focus nodes behind for a
    // moment, and a window focus change in that moment would find them.
    final navigation =
        _firstFrameDone &&
        widget.setupComplete &&
        !widget.emergencyHold &&
        configuration.isNotEmpty &&
        !_standalone(path);
    final current = _tabOf(path);
    _letTabLeaveThePage();
    final navWidth = !navigation
        ? 0.0
        : size == NouriLayoutSize.desktop
        ? NouriLayout.sidebarWidth
        : NouriLayout.railWidth;
    final maxColumn = size == NouriLayoutSize.desktop ? NouriLayout.desktopColumn : NouriLayout.tabletColumn;
    final column = (media.size.width - navWidth).clamp(0.0, maxColumn);
    void select(int index) => router.go(Routes.tabs[index]);
    void add() => router.go(Routes.add(Routes.tabs[current ?? 0]));
    final tabs = widget.tabs;
    final addLabel = widget.addLabel;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: navigation ? _onTab : null,
      child: ColoredBox(
        color: NouriColors.paper,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (navigation)
              // One traversal group: it sits left of the page and both are
              // full height, so the reading order puts the whole navigation
              // first, then the page (WCAG 2.4.3). Above the Navigator there
              // is no Material, so give the navigation its own (text style,
              // ink).
              FocusTraversalGroup(
                child: Focus(
                  focusNode: _navigationFocus,
                  child: Material(
                    type: MaterialType.transparency,
                    child: size == NouriLayoutSize.desktop
                        ? NouriSidebar(
                            tabs: tabs,
                            currentIndex: current,
                            onSelect: select,
                            onAdd: add,
                            addLabel: addLabel,
                            label: widget.navigationLabel,
                          )
                        : NouriRail(
                            tabs: tabs,
                            currentIndex: current,
                            onSelect: select,
                            onAdd: add,
                            addLabel: addLabel,
                            label: widget.navigationLabel,
                          ),
                  ),
                ),
              ),
            Expanded(
              child: Center(
                child: Container(
                  width: column,
                  decoration: size == NouriLayoutSize.desktop
                      ? const BoxDecoration(
                          color: NouriColors.paper,
                          border: Border.symmetric(vertical: BorderSide(color: NouriColors.lineRule)),
                        )
                      : null,
                  child: MediaQuery(
                    data: media.copyWith(size: Size(column, media.size.height)),
                    child: NouriLayout(
                      size: size,
                      sideNavigation: navigation,
                      // A semantics boundary of its own: the routes' modal
                      // barriers block the semantics of everything painted
                      // before them up to the nearest boundary, which without
                      // this would include the navigation beside the column.
                      child: Semantics(container: true, child: ClipRect(child: widget.child)),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tablet navigation: the paprika Add button, then the four tabs, down the
/// left edge.
class NouriRail extends StatelessWidget {
  const NouriRail({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onSelect,
    required this.onAdd,
    required this.addLabel,
    this.label = 'Navigation',
  });

  final List<NouriTabItem> tabs;
  final int? currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;
  final String addLabel;

  /// What a screen reader calls it.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: NouriLayout.railWidth,
      decoration: const BoxDecoration(
        color: NouriColors.paperRaised,
        border: Border(right: BorderSide(color: NouriColors.lineRule)),
      ),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: label,
        // Scrolls in a short window (a phone on its side is a tablet by
        // width), so nothing overflows.
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: NouriInsets.top(context)),
              _AddCircle(onTap: onAdd, label: addLabel),
              const SizedBox(height: NouriSpace.x24),
              for (var i = 0; i < tabs.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: NouriSpace.x8),
                  child: _RailTab(item: tabs[i], selected: i == currentIndex, onTap: () => onSelect(i)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailTab extends StatelessWidget {
  const _RailTab({required this.item, required this.selected, required this.onTap});

  final NouriTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? NouriColors.ink : NouriColors.textMuted;
    return SizedBox(
      width: 72,
      height: 64,
      child: NouriTap(
        onTap: onTap,
        selected: selected,
        color: selected ? NouriColors.fillSegment : Colors.transparent,
        borderRadius: BorderRadius.circular(NouriRadius.medium),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: NouriSpace.x4,
          children: [
            NouriIcon(item.icon, size: 24, strokeWidth: 1.7, color: color, round: true),
            Text(item.label, style: (selected ? NouriText.tabSelected : NouriText.tab).copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

class _AddCircle extends StatelessWidget {
  const _AddCircle({required this.onTap, required this.label});

  static const double size = 56;

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: NouriTap(
        onTap: onTap,
        semanticLabel: label,
        color: NouriColors.paprika,
        borderRadius: BorderRadius.circular(size / 2),
        shadows: NouriShadows.addButton,
        child: const Center(
          child: NouriIcon(NouriIcons.plus, size: 24, strokeWidth: 2.2, color: NouriColors.surface, round: true),
        ),
      ),
    );
  }
}

/// Desktop navigation: the wordmark, "Add a meal", then the four tabs with
/// their names, as a quiet column on raised paper.
class NouriSidebar extends StatelessWidget {
  const NouriSidebar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onSelect,
    required this.onAdd,
    required this.addLabel,
    this.label = 'Navigation',
  });

  final List<NouriTabItem> tabs;
  final int? currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;
  final String addLabel;

  /// What a screen reader calls it.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: NouriLayout.sidebarWidth,
      decoration: const BoxDecoration(
        color: NouriColors.paperRaised,
        border: Border(right: BorderSide(color: NouriColors.lineRule)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: label,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: NouriInsets.top(context)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x12),
                child: Semantics(
                  header: true,
                  child: Text('Nouri', style: NouriText.display.copyWith(color: NouriColors.ink)),
                ),
              ),
              const SizedBox(height: NouriSpace.x24),
              _AddPill(onTap: onAdd, label: addLabel),
              const SizedBox(height: NouriSpace.x24),
              for (var i = 0; i < tabs.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: NouriSpace.x4),
                  child: _SidebarTab(item: tabs[i], selected: i == currentIndex, onTap: () => onSelect(i)),
                ),
              const SizedBox(height: NouriSpace.x16),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarTab extends StatelessWidget {
  const _SidebarTab({required this.item, required this.selected, required this.onTap});

  final NouriTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? NouriColors.ink : NouriColors.textSecondary;
    return SizedBox(
      height: 48,
      child: NouriTap(
        onTap: onTap,
        selected: selected,
        color: selected ? NouriColors.fillSegment : Colors.transparent,
        borderRadius: BorderRadius.circular(NouriRadius.medium),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x12),
          child: Row(
            spacing: NouriSpace.x12,
            children: [
              NouriIcon(item.icon, size: 22, strokeWidth: 1.7, color: color, round: true),
              Expanded(
                child: Text(
                  item.label,
                  style: (selected ? NouriText.label : NouriText.labelQuiet).copyWith(color: color),
                ),
              ),
              if (selected)
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(color: NouriColors.paprika, shape: BoxShape.circle),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddPill extends StatelessWidget {
  const _AddPill({required this.onTap, required this.label});

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: NouriTap(
        onTap: onTap,
        color: NouriColors.paprika,
        borderRadius: BorderRadius.circular(24),
        shadows: NouriShadows.addButton,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: NouriSpace.x8,
          children: [
            const NouriIcon(NouriIcons.plus, size: 20, strokeWidth: 2.2, color: NouriColors.surface, round: true),
            Text(label, style: NouriText.label.copyWith(color: NouriColors.surface)),
          ],
        ),
      ),
    );
  }
}
