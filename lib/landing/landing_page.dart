import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/fruit_type.dart';
import '../widgets/sliced_fruit_painter.dart';
import 'editorial_widgets.dart';
import 'fruit_pattern_background.dart';

/// Official Flutter Web Landing Page for Fruit Focus.
class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _fruitsKey = GlobalKey();
  final _installKey = GlobalKey();
  final _supportKey = GlobalKey();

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
      'curl -L -o fruit-focus.deb https://github.com/franbs2/fruit_focus/releases/latest/download/fruit-focus_1.0.0_amd64.deb && sudo apt install -y ./fruit-focus.deb';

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
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: Stack(
        children: [
          const Positioned.fill(child: FruitPatternBackground()),
          SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 36),
                      _buildHero(context),
                      const SizedBox(height: 56),
                      _buildFruitShowcase(context),
                      const SizedBox(height: 56),
                      _buildWhySection(context),
                      const SizedBox(height: 56),
                      _buildInstallSection(context),
                      const SizedBox(height: 56),
                      _buildCommunitySection(context),
                      const SizedBox(height: 48),
                      _buildFooter(),
                      const SizedBox(height: 16),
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

  Widget _buildHeader(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 600;

    return EditorialCard(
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
          const Text(
            'Fruit Focus',
            style: TextStyle(
              color: Color(0xFF1F2421),
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const Spacer(),
          if (!isCompact) ...[
            _HeaderLink(
              label: 'Frutas',
              onTap: () => _scrollTo(_fruitsKey),
            ),
            _HeaderLink(
              label: 'Instalar',
              onTap: () => _scrollTo(_installKey),
            ),
            _HeaderLink(
              label: 'Apoiar',
              onTap: () => _scrollTo(_supportKey),
            ),
          ],
          _HeaderLink(
            label: 'GitHub',
            onTap: () => _openUrl(_repoUrl),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 780;

    final heroCopy = EditorialCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4EC),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0xFFC8E6C9)),
            ),
            child: const Text(
              'Linux Desktop • 100% Offline • MIT',
              style: TextStyle(
                color: Color(0xFF2E7D32),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Um timer Pomodoro leve, visual e sem distrações para o seu desktop Linux.',
            style: TextStyle(
              color: Color(0xFF1F2421),
              fontSize: 30,
              height: 1.18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'O app flutua discretamente sobre suas janelas com fundo 100% transparente e só mostra o relógio quando você passa o mouse por cima.',
            style: TextStyle(
              color: Color(0xFF525B56),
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
                label: const Text(
                  'Baixar para Linux',
                  style: TextStyle(fontWeight: FontWeight.w700),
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
                label: const Text(
                  'Código no GitHub',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1F2421),
                  side: const BorderSide(color: Color(0xFFD8D0C5)),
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

  Widget _buildFruitShowcase(BuildContext context) {
    return Column(
      key: _fruitsKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeading(
          eyebrow: 'ILUSTRAÇÕES EM CUSTOMPAINTER',
          title: 'Escolha o sabor do seu foco',
          subtitle:
              'Clique em qualquer fruta abaixo para testá-la ao vivo no widget acima. Cada fruta guarda sua própria categoria editável.',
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
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? fruit.accentColor
                                : const Color(0xFFE8E2D9),
                            width: isSelected ? 1.8 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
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
                              fruit.label,
                              style: const TextStyle(
                                color: Color(0xFF1F2421),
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
                                color: const Color(0xFFF3EFEA),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                fruit.defaultCategory,
                                style: const TextStyle(
                                  color: Color(0xFF525B56),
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

  Widget _buildWhySection(BuildContext context) {
    const items = [
      (
        icon: Icons.layers_clear_rounded,
        color: Color(0xFFD93829),
        title: 'Flutua sem atrapalhar',
        desc:
            'Janela frameless com transparência real no Linux (GDK RGBA), sempre visível no canto que você escolher.',
      ),
      (
        icon: Icons.visibility_outlined,
        color: Color(0xFFEF6C00),
        title: 'Sem ansiedade de relógio',
        desc:
            'Durante o foco você vê apenas a fruta girando. Os números MM:SS aparecem só quando você passa o mouse.',
      ),
      (
        icon: Icons.autorenew_rounded,
        color: Color(0xFF2E7D32),
        title: 'Ciclos no seu ritmo',
        desc:
            'Configure foco, pausa curta, pausa longa e quantidade de ciclos, com pulso visual nos últimos 10 segundos.',
      ),
      (
        icon: Icons.lock_outline_rounded,
        color: Color(0xFF1F2421),
        title: '100% offline e privado',
        desc:
            'Sem conta, sem nuvem e sem rastreamento. Todo o histórico de tarefas e estatísticas fica só no seu computador.',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeading(
          eyebrow: 'SIMPLES POR PROPÓSITO',
          title: 'Por que usar o Fruit Focus?',
          subtitle:
              'Feito para acompanhar sua leitura, código ou estudo sem disputar atenção na tela.',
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: item.color.withValues(alpha: 0.10),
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
                                style: const TextStyle(
                                  color: Color(0xFF1F2421),
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.desc,
                                style: const TextStyle(
                                  color: Color(0xFF525B56),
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

  Widget _buildInstallSection(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 700;

    final appImageCard = _InstallCard(
      badge: 'Universal',
      badgeColor: const Color(0xFF2E7D32),
      title: 'AppImage (Funciona em qualquer Linux)',
      command: _appImageCmd,
      onCopy: () => _copyText(
        _appImageCmd,
        'Comando AppImage copiado!',
      ),
    );

    final debCard = _InstallCard(
      badge: 'Ubuntu / Mint / Debian',
      badgeColor: const Color(0xFFEF6C00),
      title: 'Pacote .deb',
      command: _debCmd,
      onCopy: () => _copyText(
        _debCmd,
        'Comando .deb copiado!',
      ),
    );

    return Column(
      key: _installKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeading(
          eyebrow: 'INSTALAÇÃO NO LINUX',
          title: 'Como Instalar no Linux',
          subtitle: 'Copie um dos comandos abaixo e cole no seu terminal.',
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
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: const Text(
              'Prefere baixar manualmente? Acesse a página de Releases no GitHub.',
              style: TextStyle(
                color: Color(0xFF525B56),
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommunitySection(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 720;

    final bugCard = EditorialCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'COMUNIDADE & FEEDBACK',
            style: TextStyle(
              color: Color(0xFF2E7D32),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Encontrou algum bug ou tem uma ideia?',
            style: TextStyle(
              color: Color(0xFF1F2421),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Seu feedback ajuda a deixar o Fruit Focus ainda melhor em diferentes compositores Linux. Abra uma issue para relatar problemas ou sugerir novas frutas.',
            style: TextStyle(
              color: Color(0xFF525B56),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => _openUrl(_issuesUrl),
            icon: const Icon(Icons.bug_report_outlined, size: 18),
            label: const Text(
              'Abrir Issue no GitHub',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF1F2421),
              side: const BorderSide(color: Color(0xFFD8D0C5)),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'APOIE O PROJETO',
            style: TextStyle(
              color: Color(0xFFD93829),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Apoie o desenvolvimento',
            style: TextStyle(
              color: Color(0xFF1F2421),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'O Fruit Focus é gratuito e código aberto (MIT). Se ele te ajuda no dia a dia, você pode apoiar o desenvolvimento:',
            style: TextStyle(
              color: Color(0xFF525B56),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EFEA),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE8E2D9)),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chave Pix',
                        style: TextStyle(
                          color: Color(0xFF525B56),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2),
                      SelectableText(
                        _pixKey,
                        style: TextStyle(
                          color: Color(0xFF1F2421),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => _copyText(_pixKey, 'Chave Pix copiada!'),
                  child: const Text(
                    'Copiar',
                    style: TextStyle(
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
                  foregroundColor: const Color(0xFF1F2421),
                  side: const BorderSide(color: Color(0xFFD8D0C5)),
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
                label: const Text('Estrela no GitHub'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1F2421),
                  side: const BorderSide(color: Color(0xFFD8D0C5)),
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

  Widget _buildFooter() {
    return EditorialCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Fruit Focus • Feito com Flutter para Linux • ',
                style: TextStyle(color: Color(0xFF525B56), fontSize: 13),
              ),
              InkWell(
                onTap: () => _openUrl(_repoUrl),
                child: const Text(
                  'Repositório no GitHub',
                  style: TextStyle(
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
              color: const Color(0xFFF3EFEA),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0xFFE8E2D9)),
            ),
            child: const Text(
              'Licença MIT',
              style: TextStyle(
                color: Color(0xFF1F2421),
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

class _HeaderLink extends StatelessWidget {
  const _HeaderLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF525B56),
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
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: const TextStyle(
            color: Color(0xFF2E7D32),
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF1F2421),
            fontSize: 25,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xFF525B56),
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
    required this.onCopy,
  });

  final String badge;
  final Color badgeColor;
  final String title;
  final String command;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return EditorialCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.12),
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
            style: const TextStyle(
              color: Color(0xFF1F2421),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EFEA),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE8E2D9)),
            ),
            child: SelectableText(
              command,
              style: const TextStyle(
                color: Color(0xFF1F2421),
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
              label: const Text(
                'Copiar comando',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF1F2421),
                side: const BorderSide(color: Color(0xFFD8D0C5)),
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
