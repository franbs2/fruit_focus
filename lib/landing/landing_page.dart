import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_strings.dart';
import '../models/fruit_type.dart';
import '../theme/app_theme.dart';
import '../widgets/sliced_fruit_painter.dart';
import 'editorial_widgets.dart';
import 'fruit_pattern_background.dart';

/// Official Flutter Web Landing Page for Fruit Focus (PT/EN, Light/Dark).
/// Wraps the central 960px column in a solid container so the botanical fruit
/// pattern frames only the outer lateral margins.
class LandingPage extends StatefulWidget {
  const LandingPage({
    super.key,
    this.initialLocale,
    this.initialDarkMode = false,
  });

  final AppLocale? initialLocale;
  final bool initialDarkMode;

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _fruitsKey = GlobalKey();
  final _installKey = GlobalKey();
  final _supportKey = GlobalKey();

  late AppLocale _locale;
  late bool _isDarkMode;
  FruitType _activeFruit = FruitType.tomato;

  static const _repoUrl = 'https://github.com/franbs2/fruit_focus';
  static const _releasesUrl = 'https://github.com/franbs2/fruit_focus/releases';
  static const _issuesUrl = 'https://github.com/franbs2/fruit_focus/issues/new';
  static const _kofiUrl = 'https://ko-fi.com/franbs';
  static const _sponsorsUrl = 'https://github.com/sponsors/franbs2';
  static const _pixKey = 'franciellensousaaraujo@gmail.com';

  static const _appImageCmd =
      'curl -L -o FruitFocus-x86_64.AppImage https://github.com/franbs2/fruit_focus/releases/latest/download/FruitFocus-x86_64.AppImage && chmod +x FruitFocus-x86_64.AppImage && ./FruitFocus-x86_64.AppImage';
  static const _debCmd =
      'curl -L -o fruit-focus-amd64.deb https://github.com/franbs2/fruit_focus/releases/latest/download/fruit-focus-amd64.deb && sudo apt install -y ./fruit-focus-amd64.deb';

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale ?? AppLocale.fromSystem();
    _isDarkMode = widget.initialDarkMode;
  }

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _copyText(String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF1F2421),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _cycleFruit() {
    final values = FruitType.values;
    final nextIndex = (values.indexOf(_activeFruit) + 1) % values.length;
    setState(() => _activeFruit = values[nextIndex]);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(_locale);
    final t = _isDarkMode
        ? const AppThemeColors(
            isDark: true,
            windowBg: Color(0xFF18181F),
            cardBg: Color(0xFF1F2029),
            inputBg: Color(0xFF14151B),
            border: Color(0xFF2B2E3B),
            textPrimary: Color(0xFFF3F4F8),
            textSecondary: Color(0xFFA4A9BE),
            pillBg: Color(0xD914151B),
            pillText: Color(0xFFF3F4F8),
            hoverBadgeBg: Color(0xBD121318),
            hoverBadgeText: Colors.white,
          )
        : AppThemeColors.light;

    final columnSurface = _isDarkMode ? const Color(0xFF18181F) : Colors.white;

    return Scaffold(
      backgroundColor:
          _isDarkMode ? const Color(0xFF121218) : const Color(0xFFFAF8F5),
      body: Stack(
        children: [
          Positioned.fill(
            child: FruitPatternBackground(isDarkMode: _isDarkMode),
          ),
          SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 1020,
                  minHeight: MediaQuery.sizeOf(context).height,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: columnSurface,
                    border: Border.symmetric(
                      vertical: BorderSide(
                        color: _isDarkMode
                            ? Colors.white10
                            : const Color(0xFFE8E2D9),
                        width: 1,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(context, s, t),
                      const SizedBox(height: 36),
                      _buildHero(context, s, t),
                      const SizedBox(height: 56),
                      _buildFruitShowcase(context, s, t),
                      const SizedBox(height: 56),
                      _buildWhySection(context, s, t),
                      const SizedBox(height: 56),
                      _buildInstallSection(context, s, t),
                      const SizedBox(height: 56),
                      _buildCommunitySection(context, s, t),
                      const SizedBox(height: 48),
                      _buildFooter(s, t),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppStrings s, AppThemeColors t) {
    final isCompact = MediaQuery.sizeOf(context).width < 660;

    return EditorialCard(
      theme: t,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CustomPaint(
              painter: SlicedFruitPainter(
                fruit: _activeFruit,
                progress: 1.0,
                showProgressRing: false,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Fruit Focus',
            style: TextStyle(
              color: t.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const Spacer(),
          if (!isCompact) ...[
            _HeaderLink(
              label: s.navFruits,
              theme: t,
              onTap: () => _scrollTo(_fruitsKey),
            ),
            _HeaderLink(
              label: s.navInstall,
              theme: t,
              onTap: () => _scrollTo(_installKey),
            ),
            _HeaderLink(
              label: s.navSupport,
              theme: t,
              onTap: () => _scrollTo(_supportKey),
            ),
          ],
          _HeaderLink(
            label: 'GitHub',
            theme: t,
            onTap: () => _openUrl(_repoUrl),
          ),
          const SizedBox(width: 6),
          IconButton(
            onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
            tooltip: _isDarkMode ? s.lightLabel : s.darkLabel,
            splashRadius: 18,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            icon: Icon(
              _isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 18,
              color: t.textSecondary,
            ),
          ),
          const SizedBox(width: 6),
          _LanguageToggle(
            locale: _locale,
            theme: t,
            onSelect: (next) => setState(() => _locale = next),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context, AppStrings s, AppThemeColors t) {
    final isNarrow = MediaQuery.sizeOf(context).width < 780;

    final heroCopy = EditorialCard(
      theme: t,
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: t.isDark
                  ? const Color(0x262E7D32)
                  : const Color(0xFFEAF4EC),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: t.isDark
                    ? const Color(0x554CAF50)
                    : const Color(0xFFC8E6C9),
              ),
            ),
            child: Text(
              s.heroBadge,
              style: TextStyle(
                color: t.isDark
                    ? const Color(0xFF81C784)
                    : const Color(0xFF2E7D32),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            s.heroTitle,
            style: TextStyle(
              color: t.textPrimary,
              fontSize: 30,
              height: 1.18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            s.heroSubtitle,
            style: TextStyle(
              color: t.textSecondary,
              fontSize: 15.5,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ElevatedButton.icon(
                onPressed: () => _scrollTo(_installKey),
                icon: const Icon(Icons.download_rounded, size: 19),
                label: Text(
                  s.downloadForLinux,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD93829),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _openUrl(_repoUrl),
                icon: const Icon(Icons.code_rounded, size: 18),
                label: Text(
                  s.codeOnGithub,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: t.textPrimary,
                  side: BorderSide(color: t.border),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final preview = InteractiveWidgetPreview(
      fruit: _activeFruit,
      locale: _locale,
      theme: t,
      onCycleFruit: _cycleFruit,
    );

    if (isNarrow) {
      return Column(
        children: [
          heroCopy,
          const SizedBox(height: 20),
          preview,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 6, child: heroCopy),
        const SizedBox(width: 24),
        Expanded(flex: 5, child: preview),
      ],
    );
  }

  Widget _buildFruitShowcase(
    BuildContext context,
    AppStrings s,
    AppThemeColors t,
  ) {
    return Column(
      key: _fruitsKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          eyebrow: s.fruitsEyebrow,
          title: s.fruitsTitle,
          subtitle: s.fruitsSubtitle,
          theme: t,
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width > 780 ? 4 : (width > 520 ? 3 : 2);
            const spacing = 14.0;
            final cardWidth = (width - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: FruitType.values.map((fruit) {
                final isSelected = fruit == _activeFruit;
                return SizedBox(
                  width: cardWidth,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => setState(() => _activeFruit = fruit),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: t.isDark ? t.cardBg : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? fruit.accentColor : t.border,
                            width: isSelected ? 1.8 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: t.isDark ? 0.20 : 0.04,
                              ),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              width: 68,
                              height: 68,
                              child: CustomPaint(
                                painter: SlicedFruitPainter(
                                  fruit: fruit,
                                  progress: 1.0,
                                  showProgressRing: isSelected,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              fruit.labelFor(_locale),
                              style: TextStyle(
                                color: t.textPrimary,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: t.inputBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                fruit.defaultCategoryFor(_locale),
                                style: TextStyle(
                                  color: t.textSecondary,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildWhySection(
    BuildContext context,
    AppStrings s,
    AppThemeColors t,
  ) {
    final items = [
      (
        icon: Icons.layers_clear_rounded,
        color: const Color(0xFFD93829),
        title: s.why1Title,
        desc: s.why1Desc,
      ),
      (
        icon: Icons.visibility_outlined,
        color: const Color(0xFFEF6C00),
        title: s.why2Title,
        desc: s.why2Desc,
      ),
      (
        icon: Icons.autorenew_rounded,
        color: const Color(0xFF2E7D32),
        title: s.why3Title,
        desc: s.why3Desc,
      ),
      (
        icon: Icons.lock_outline_rounded,
        color: t.textPrimary,
        title: s.why4Title,
        desc: s.why4Desc,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          eyebrow: s.whyEyebrow,
          title: s.whyTitle,
          subtitle: s.whySubtitle,
          theme: t,
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final isTwoCols = constraints.maxWidth >= 620;
            final cardWidth = isTwoCols
                ? (constraints.maxWidth - 16) / 2
                : constraints.maxWidth;

            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: items.map((item) {
                return SizedBox(
                  width: cardWidth,
                  child: EditorialCard(
                    theme: t,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: item.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(item.icon, color: item.color, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: TextStyle(
                                  color: t.textPrimary,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.desc,
                                style: TextStyle(
                                  color: t.textSecondary,
                                  fontSize: 13.5,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildInstallSection(
    BuildContext context,
    AppStrings s,
    AppThemeColors t,
  ) {
    final isNarrow = MediaQuery.sizeOf(context).width < 700;

    final appImageCard = _InstallCard(
      badge: 'Universal',
      badgeColor: const Color(0xFF2E7D32),
      title: s.appImageTitle,
      command: _appImageCmd,
      copyLabel: s.copyCommand,
      theme: t,
      onCopy: () => _copyText(_appImageCmd, s.appImageCopied),
    );

    final debCard = _InstallCard(
      badge: 'Ubuntu / Mint / Debian',
      badgeColor: const Color(0xFFEF6C00),
      title: s.debTitle,
      command: _debCmd,
      copyLabel: s.copyCommand,
      theme: t,
      onCopy: () => _copyText(_debCmd, s.debCopied),
    );

    return Column(
      key: _installKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          eyebrow: s.installEyebrow,
          title: s.installTitle,
          subtitle: s.installSubtitle,
          theme: t,
        ),
        const SizedBox(height: 20),
        if (isNarrow) ...[
          appImageCard,
          const SizedBox(height: 16),
          debCard,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: appImageCard),
              const SizedBox(width: 16),
              Expanded(child: debCard),
            ],
          ),
        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            onPressed: () => _openUrl(_releasesUrl),
            icon: Icon(
              Icons.open_in_new_rounded,
              size: 16,
              color: t.textSecondary,
            ),
            label: Text(
              s.manualDownload,
              style: TextStyle(
                color: t.textSecondary,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommunitySection(
    BuildContext context,
    AppStrings s,
    AppThemeColors t,
  ) {
    final isNarrow = MediaQuery.sizeOf(context).width < 720;

    final bugCard = EditorialCard(
      theme: t,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.feedbackEyebrow,
            style: TextStyle(
              color: t.isDark
                  ? const Color(0xFF81C784)
                  : const Color(0xFF2E7D32),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            s.feedbackTitle,
            style: TextStyle(
              color: t.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            s.feedbackDesc,
            style: TextStyle(
              color: t.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => _openUrl(_issuesUrl),
            icon: const Icon(Icons.bug_report_outlined, size: 18),
            label: Text(
              s.openIssue,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: t.textPrimary,
              side: BorderSide(color: t.border),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 13,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );

    final supportCard = EditorialCard(
      theme: t,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'APOIE / SUPPORT',
            style: TextStyle(
              color: Color(0xFFD93829),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            s.supportTitle,
            style: TextStyle(
              color: t.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            s.supportDesc,
            style: TextStyle(
              color: t.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: t.inputBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: t.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.pixLabel,
                        style: TextStyle(
                          color: t.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      SelectableText(
                        _pixKey,
                        style: TextStyle(
                          color: t.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => _copyText(_pixKey, s.pixCopied),
                  child: Text(
                    s.copyWord,
                    style: const TextStyle(
                      color: Color(0xFFD93829),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton(
                onPressed: () => _openUrl(_kofiUrl),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF6C00),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Ko-fi'),
              ),
              OutlinedButton(
                onPressed: () => _openUrl(_sponsorsUrl),
                style: OutlinedButton.styleFrom(
                  foregroundColor: t.textPrimary,
                  side: BorderSide(color: t.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('GitHub Sponsors'),
              ),
              OutlinedButton.icon(
                onPressed: () => _openUrl(_repoUrl),
                icon: const Icon(
                  Icons.star_border_rounded,
                  size: 17,
                  color: Color(0xFFEF6C00),
                ),
                label: Text(s.starGithub),
                style: OutlinedButton.styleFrom(
                  foregroundColor: t.textPrimary,
                  side: BorderSide(color: t.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return Container(
      key: _supportKey,
      child: isNarrow
          ? Column(
              children: [
                bugCard,
                const SizedBox(height: 16),
                supportCard,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: bugCard),
                const SizedBox(width: 16),
                Expanded(child: supportCard),
              ],
            ),
    );
  }

  Widget _buildFooter(AppStrings s, AppThemeColors t) {
    return EditorialCard(
      theme: t,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                s.footerMadeWith,
                style: TextStyle(color: t.textSecondary, fontSize: 13),
              ),
              InkWell(
                onTap: () => _openUrl(_repoUrl),
                child: Text(
                  s.footerRepo,
                  style: const TextStyle(
                    color: Color(0xFFD93829),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: t.inputBg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: t.border),
            ),
            child: Text(
              s.footerLicense,
              style: TextStyle(
                color: t.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle({
    required this.locale,
    required this.theme,
    required this.onSelect,
  });

  final AppLocale locale;
  final AppThemeColors theme;
  final ValueChanged<AppLocale> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: theme.inputBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: AppLocale.values.map((item) {
          final isSelected = item == locale;
          return GestureDetector(
            onTap: () => onSelect(item),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? (theme.isDark ? const Color(0xFF2B2E3B) : Colors.white)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 4,
                        ),
                      ]
                    : null,
              ),
              child: Text(
                item.shortLabel,
                style: TextStyle(
                  color: isSelected ? theme.textPrimary : theme.textSecondary,
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _HeaderLink extends StatelessWidget {
  const _HeaderLink({
    required this.label,
    required this.theme,
    required this.onTap,
  });

  final String label;
  final AppThemeColors theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: theme.textSecondary,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.theme,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final AppThemeColors theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: TextStyle(
            color: theme.isDark
                ? const Color(0xFF81C784)
                : const Color(0xFF2E7D32),
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: TextStyle(
            color: theme.textPrimary,
            fontSize: 25,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: TextStyle(
            color: theme.textSecondary,
            fontSize: 14.5,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _InstallCard extends StatelessWidget {
  const _InstallCard({
    required this.badge,
    required this.badgeColor,
    required this.title,
    required this.command,
    required this.copyLabel,
    required this.theme,
    required this.onCopy,
  });

  final String badge;
  final Color badgeColor;
  final String title;
  final String command;
  final String copyLabel;
  final AppThemeColors theme;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return EditorialCard(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badge,
              style: TextStyle(
                color: badgeColor,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              color: theme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.inputBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: theme.border),
            ),
            child: SelectableText(
              command,
              style: TextStyle(
                color: theme.textPrimary,
                fontSize: 12,
                height: 1.45,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: onCopy,
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(
                copyLabel,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.textPrimary,
                side: BorderSide(color: theme.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
