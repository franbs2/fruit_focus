import 'dart:ui';

/// Supported UI languages for both the Linux Desktop app and the Web Landing Page.
enum AppLocale {
  pt('pt', 'PT'),
  en('en', 'EN');

  const AppLocale(this.code, this.shortLabel);

  final String code;
  final String shortLabel;

  static AppLocale fromCode(String? code) {
    return code == 'en' ? AppLocale.en : AppLocale.pt;
  }

  static AppLocale fromSystem() {
    return PlatformDispatcher.instance.locale.languageCode == 'en'
        ? AppLocale.en
        : AppLocale.pt;
  }
}

/// Centralized PT / EN copy for Fruit Focus.
class AppStrings {
  const AppStrings(this.locale);

  final AppLocale locale;

  bool get isEn => locale == AppLocale.en;

  // --- Shared / App Top Bar ---
  String get appTitle => 'Fruit Focus';
  String get tabTimer => 'Timer';
  String get tabFruits => isEn ? 'Fruits' : 'Frutas';
  String get tabStats => isEn ? 'Stats' : 'Estatísticas';
  String get activeFruitLabel => isEn ? 'Active fruit' : 'Fruta ativa';
  String get fruitCategoryLabel =>
      isEn ? 'Task / category for this fruit' : 'Tarefa / categoria desta fruta';
  String get closeTooltip => isEn ? 'Close' : 'Fechar';
  String get soundOnTooltip => isEn ? 'Sound on' : 'Som ativado';
  String get soundOffTooltip => isEn ? 'Sound muted' : 'Som mudo';

  // --- Config Screen ---
  String get chooseFruit => isEn ? 'CHOOSE YOUR FRUIT' : 'ESCOLHA SUA FRUTA';
  String categoryDialogTitle(String fruitLabel) =>
      isEn ? 'Category for $fruitLabel' : 'Categoria para $fruitLabel';
  String get cancel => isEn ? 'Cancel' : 'Cancelar';
  String get save => isEn ? 'Save' : 'Salvar';
  String get taskHint =>
      isEn ? 'What are you focusing on?' : 'O que você vai focar agora?';
  String get focusDuration => isEn ? 'FOCUS DURATION' : 'TEMPO DE FOCO';
  String get shortBreak => isEn ? 'SHORT BREAK' : 'PAUSA CURTA';
  String get longBreak => isEn ? 'LONG BREAK' : 'PAUSA LONGA';
  String get cyclesUntilLong =>
      isEn ? 'CYCLES TO LONG BREAK' : 'CICLOS ATÉ PAUSA LONGA';
  String get widgetSizeLabel => isEn ? 'Size' : 'Tam.';
  String get autoBreaks => isEn ? 'Auto breaks' : 'Auto intervalos';
  String get themeLabel => isEn ? 'Theme' : 'Tema';
  String get lightLabel => isEn ? 'Light' : 'Claro';
  String get darkLabel => isEn ? 'Dark' : 'Escuro';
  String get languageLabel => isEn ? 'Language' : 'Idioma';
  String get startFocus => isEn ? 'Start Focus' : 'Iniciar Foco';

  // --- Floating Widget ---
  String get defaultFocusLabel => isEn ? 'Focus' : 'Foco';
  String get shortBreakPill => isEn ? 'Short Break ☕' : 'Pausa Curta ☕';
  String get longBreakPill => isEn ? 'Long Break 🌿' : 'Pausa Longa 🌿';
  String get resumeTooltip => isEn ? 'Resume' : 'Retomar';
  String get pauseTooltip => isEn ? 'Pause' : 'Pausar';
  String get skipBreakTooltip => isEn ? 'Skip break' : 'Pular pausa';
  String get cancelTooltip => isEn ? 'Cancel' : 'Cancelar';

  // --- Stats Tab ---
  String get pomodorosLabel => 'Pomodoros';
  String get totalTimeLabel => isEn ? 'Total Time' : 'Tempo Total';
  String get todayFocusLabel => isEn ? 'Focus Today' : 'Foco Hoje';
  String get categoryDistTitle =>
      isEn ? 'DISTRIBUTION BY CATEGORY' : 'DISTRIBUIÇÃO POR CATEGORIA';
  String get completedTasksTitle =>
      isEn ? 'COMPLETED TASKS' : 'TAREFAS CONCLUÍDAS';
  String get clearButton => isEn ? 'Clear' : 'Limpar';
  String get clearDialogTitle =>
      isEn ? 'Clear history?' : 'Limpar histórico?';
  String get clearDialogBody => isEn
      ? 'All completed tasks in the list will be removed.'
      : 'Todas as tarefas concluídas da lista serão removidas.';
  String get emptyHistoryTitle =>
      isEn ? 'No completed tasks yet' : 'Nenhuma tarefa concluída ainda';
  String get emptyHistoryBody => isEn
      ? 'Complete your first focus cycle to track your history here.'
      : 'Conclua seu primeiro ciclo de foco para acompanhar seu histórico aqui.';
  String get todayWord => isEn ? 'Today' : 'Hoje';
  String get yesterdayWord => isEn ? 'Yesterday' : 'Ontem';

  // --- Notifications ---
  String get untitledFocus => isEn ? 'Untitled focus' : 'Foco sem título';
  String get focusDoneTitle => isEn ? 'Focus complete! 🍅' : 'Foco concluído! 🍅';
  String focusDoneBody(int minutes, String task) => isEn
      ? 'Break time! You completed $minutes minutes on $task.'
      : 'Hora da pausa! Você completou $minutes minutos em $task.';
  String get breakDoneTitle => isEn ? 'Break finished! ⚡' : 'Pausa encerrada! ⚡';
  String get breakDoneBody => isEn
      ? 'Ready for the next focus cycle.'
      : 'Pronto para o próximo ciclo de foco.';

  // --- Landing Page ---
  String get navFruits => isEn ? 'Fruits' : 'Frutas';
  String get navInstall => isEn ? 'Install' : 'Instalar';
  String get navSupport => isEn ? 'Support' : 'Apoiar';
  String get heroBadge =>
      isEn ? 'Linux Desktop • 100% Offline • MIT' : 'Linux Desktop • 100% Offline • MIT';
  String get heroTitle => isEn
      ? 'A light, visual, distraction-free Pomodoro timer for your Linux desktop.'
      : 'Um timer Pomodoro leve, visual e sem distrações para o seu desktop Linux.';
  String get heroSubtitle => isEn
      ? 'The app floats discreetly over your windows with a 100% transparent background and only reveals the clock when you hover over it.'
      : 'O app flutua discretamente sobre suas janelas com fundo 100% transparente e só mostra o relógio quando você passa o mouse por cima.';
  String get downloadForLinux =>
      isEn ? 'Download for Linux' : 'Baixar para Linux';
  String get codeOnGithub => isEn ? 'Code on GitHub' : 'Código no GitHub';
  String get previewTopbar =>
      isEn ? 'Linux Desktop • Floating Widget' : 'Desktop Linux • Widget Flutuante';
  String get previewHint => isEn
      ? 'Hover to see the clock • Click to switch fruit'
      : 'Passe o mouse para ver o relógio • Clique para trocar de fruta';
  String get fruitsEyebrow =>
      isEn ? 'CUSTOMPAINTER ILLUSTRATIONS' : 'ILUSTRAÇÕES EM CUSTOMPAINTER';
  String get fruitsTitle =>
      isEn ? 'Pick the flavor of your focus' : 'Escolha o sabor do seu foco';
  String get fruitsSubtitle => isEn
      ? 'Click any fruit below to test it live in the widget above. Each fruit keeps its own editable category.'
      : 'Clique em qualquer fruta abaixo para testá-la ao vivo no widget acima. Cada fruta guarda sua própria categoria editável.';
  String get whyEyebrow =>
      isEn ? 'SIMPLE BY DESIGN' : 'SIMPLES POR PROPÓSITO';
  String get whyTitle =>
      isEn ? 'Why use Fruit Focus?' : 'Por que usar o Fruit Focus?';
  String get whySubtitle => isEn
      ? 'Built to accompany your reading, coding, or study without competing for screen attention.'
      : 'Feito para acompanhar sua leitura, código ou estudo sem disputar atenção na tela.';
  String get why1Title =>
      isEn ? 'Floats without getting in the way' : 'Flutua sem atrapalhar';
  String get why1Desc => isEn
      ? 'Frameless window with true Linux transparency (GDK RGBA), always visible in any corner you choose.'
      : 'Janela frameless com transparência real no Linux (GDK RGBA), sempre visível no canto que você escolher.';
  String get why2Title =>
      isEn ? 'No clock anxiety' : 'Sem ansiedade de relógio';
  String get why2Desc => isEn
      ? 'During focus you only see the spinning fruit. The MM:SS numbers appear only when you hover.'
      : 'Durante o foco você vê apenas a fruta girando. Os números MM:SS aparecem só quando você passa o mouse.';
  String get why3Title =>
      isEn ? 'Cycles at your pace' : 'Ciclos no seu ritmo';
  String get why3Desc => isEn
      ? 'Customize focus, short break, long break, and cycle counts, with a gentle pulse in the final 10 seconds.'
      : 'Configure foco, pausa curta, pausa longa e quantidade de ciclos, com pulso visual nos últimos 10 segundos.';
  String get why4Title =>
      isEn ? '100% offline & private' : '100% offline e privado';
  String get why4Desc => isEn
      ? 'No account, no cloud, and no tracking. Your entire task history and stats stay strictly on your machine.'
      : 'Sem conta, sem nuvem e sem rastreamento. Todo o histórico de tarefas e estatísticas fica só no seu computador.';
  String get installEyebrow =>
      isEn ? 'LINUX INSTALLATION' : 'INSTALAÇÃO NO LINUX';
  String get installTitle =>
      isEn ? 'How to Install on Linux' : 'Como Instalar no Linux';
  String get installSubtitle => isEn
      ? 'Copy one of the commands below and paste it into your terminal.'
      : 'Copie um dos comandos abaixo e cole no seu terminal.';
  String get appImageTitle => isEn
      ? 'AppImage (Works on any Linux)'
      : 'AppImage (Funciona em qualquer Linux)';
  String get debTitle => isEn ? '.deb Package' : 'Pacote .deb';
  String get copyCommand => isEn ? 'Copy command' : 'Copiar comando';
  String get appImageCopied =>
      isEn ? 'AppImage command copied!' : 'Comando AppImage copiado!';
  String get debCopied => isEn ? '.deb command copied!' : 'Comando .deb copiado!';
  String get manualDownload => isEn
      ? 'Prefer manual download? Visit the GitHub Releases page.'
      : 'Prefere baixar manualmente? Acesse a página de Releases no GitHub.';
  String get feedbackEyebrow =>
      isEn ? 'COMMUNITY & FEEDBACK' : 'COMUNIDADE & FEEDBACK';
  String get feedbackTitle => isEn
      ? 'Found a bug or have an idea?'
      : 'Encontrou algum bug ou tem uma ideia?';
  String get feedbackDesc => isEn
      ? 'Your feedback helps make Fruit Focus even better across Linux compositors. Open an issue to report bugs or suggest new fruits.'
      : 'Seu feedback ajuda a deixar o Fruit Focus ainda melhor em diferentes compositores Linux. Abra uma issue para relatar problemas ou sugerir novas frutas.';
  String get openIssue =>
      isEn ? 'Open Issue on GitHub' : 'Abrir Issue no GitHub';
  String get supportEyebrow =>
      isEn ? 'SUPPORT THE PROJECT' : 'APOIE O PROJETO';
  String get supportTitle =>
      isEn ? 'Support development' : 'Apoie o desenvolvimento';
  String get supportDesc => isEn
      ? 'Fruit Focus is free and open source (MIT). If it helps your daily focus, you can support its development:'
      : 'O Fruit Focus é gratuito e código aberto (MIT). Se ele te ajuda no dia a dia, você pode apoiar o desenvolvimento:';
  String get pixLabel => isEn ? 'Pix Key' : 'Chave Pix';
  String get copyWord => isEn ? 'Copy' : 'Copiar';
  String get pixCopied => isEn ? 'Pix key copied!' : 'Chave Pix copiada!';
  String get starGithub => isEn ? 'Star on GitHub' : 'Estrela no GitHub';
  String get footerMadeWith => isEn
      ? 'Fruit Focus • Built with Flutter for Linux • '
      : 'Fruit Focus • Feito com Flutter para Linux • ';
  String get footerRepo =>
      isEn ? 'GitHub Repository' : 'Repositório no GitHub';
  String get footerLicense => isEn ? 'MIT License' : 'Licença MIT';
}
