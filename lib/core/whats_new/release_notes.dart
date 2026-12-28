/// The "What's new" notes, bundled in the app as constants (nothing is
/// fetched), and the pure rule for which of them to show.
library;

import 'package:pos_app/core/build_flags.dart' show cloudBackupAvailable, kCloudPurchasesAvailable;

/// One release's notes.
class ReleaseNote {
  const ReleaseNote({
    required this.version,
    required this.major,
    required this.title,
    required this.bullets,
    this.iosBullet,
    this.iosCloudBullet,
  });

  /// `major.minor.patch`, e.g. `1.2.0`.
  final String version;

  /// NOT semver major. Set by hand per release: true marks a release with
  /// major changes, worth announcing on the first open after the update.
  /// A release with `major: false` is updated past silently.
  final bool major;

  /// One short line under the headline.
  final String title;

  /// 3 to 6 short lines.
  final List<String> bullets;

  /// One extra line for iPhone and iPad builds, used when Cloud backup
  /// does not exist on this install. Null: no line.
  final String? iosBullet;

  /// The same line when Cloud backup exists ([cloudBackupAvailable]).
  /// Falls back to [iosBullet] when null.
  final String? iosCloudBullet;

  /// [bullets] plus the iOS line on iPhone and iPad. [ios] and [cloud] are
  /// injectable for tests; by default they read the real install.
  List<String> shownBullets({bool? ios, bool? cloud}) {
    final onIos = ios ?? kCloudPurchasesAvailable;
    final hasCloud = cloud ?? cloudBackupAvailable;
    final extra = hasCloud ? (iosCloudBullet ?? iosBullet) : iosBullet;
    return [...bullets, if (onIos && extra != null) extra];
  }
}

/// Shown under the bullets of every release.
const kWhatsNewOfflineLine =
    'Seus dados ficam neste aparelho. Sem conta, sem precisar de internet.';

/// The footer where Cloud backup exists on this install.
const kWhatsNewCloudLine =
    'Funciona totalmente offline. Seus dados ficam neste aparelho, a menos que você ligue o '
    'backup na nuvem.';

/// The footer for this install; [cloud] is injectable for tests.
String whatsNewFooter({bool? cloud}) =>
    (cloud ?? cloudBackupAvailable) ? kWhatsNewCloudLine : kWhatsNewOfflineLine;

/// The releases, in any order ([planWhatsNew] sorts). Add an entry per
/// release; flag it `major: true` only when it brings major changes, since
/// that is what makes the pop-up appear after an update.
const kReleaseNotes = <ReleaseNote>[
  ReleaseNote(
    version: '1.0.3',
    major: true,
    title: 'Nome novo: Comanda Eletrônica Grátis',
    bullets: [
      'O app que você conhecia como Comanda Rápida agora se chama '
          'Comanda Eletrônica Grátis. É o mesmo app, com os mesmos dados.',
      'Em Configurações, a área de apoiar ganhou um QR Code para doar '
          'apontando a câmera de outro celular.',
      'A doação agora vai para a campanha única da Império Digital, '
          'que mantém todos os nossos apps gratuitos.',
    ],
  ),
  ReleaseNote(
    version: '1.3.0',
    major: true,
    title: 'Impostos por produto, loja de exemplo e menu mais organizado',
    bullets: [
      'Impostos: defina a alíquota em cada produto e ligue ou desligue os impostos em '
          'cada venda.',
      'Aprenda fazendo: siga o ponto laranja para adicionar um produto na sua loja, '
          'ou para fazer uma venda, guardar uma comanda e fechar o dia na loja de '
          'exemplo.',
      'O menu lateral se agrupa, telas vazias mostram o próximo passo, '
          'as comandas guardadas podem ter seus nomes e o app tem um ícone novo.',
      'Correções: a prévia do desconto, os totais das comandas guardadas e o arredondamento da importação CSV '
          'agora batem com a comanda. Janelas cabem em telas pequenas e letras grandes'
          'de texto.',
      'Suporte: o WhatsApp agora é o principal jeito de falar com a gente, em Ajuda > '
          'Suporte.',
    ],
    iosBullet: 'No iPhone e no iPad, os dados da Comanda Eletrônica Grátis não fazem mais parte dos '
        'backups do iCloud ou do computador. Faça um arquivo de backup no app.',
    iosCloudBullet: 'No iPhone e no iPad, os dados da Comanda Eletrônica Grátis não fazem mais parte dos '
        'backups do iCloud ou do computador. Faça um arquivo de backup no app ou ligue '
        'o backup na nuvem opcional e pago (Entrar com Apple) em '
        'Funções.',
  ),
  ReleaseNote(
    version: '1.2.0',
    major: true,
    title: 'Gorjetas, fechamento do dia e liga/desliga de funções',
    bullets: [
      'Gorjetas: adicione gorjeta no pagamento. As gorjetas aparecem nos recibos e relatórios. '
          'Desligado até você ligar em Funções.',
      'Fechamento do dia: conte o caixa e veja o resumo do dia. '
          'Desligado até você ligar em Funções.',
      'Funções: desligue as partes do app que sua loja não usa.',
      'Estornos e cancelamentos podem devolver itens vendidos ao estoque.',
      'Abre mais rápido: a primeira tela aparece mais cedo.',
      'Apagar mais seguro: o app faz um backup antes de apagar tudo e consegue '
          'terminar um apagamento que foi interrompido.',
    ],
  ),
];

/// Splits `1.10.0` (a `+build` or `-tag` suffix is ignored) into numbers, or
/// null when it is not numeric dot-separated.
List<int>? parseVersion(String? v) {
  if (v == null) return null;
  final core = v.trim().split(RegExp(r'[+-]')).first;
  if (core.isEmpty) return null;
  final out = <int>[];
  for (final part in core.split('.')) {
    final n = int.tryParse(part);
    if (n == null || n < 0) return null;
    out.add(n);
  }
  return out;
}

/// Numeric comparison: negative when [a] < [b], 0 when equal, positive when
/// [a] > [b]. `1.10.0` is newer than `1.9.0`; a missing part counts as 0, so
/// `1.2` equals `1.2.0`. An unparsable version compares as `0`.
int compareVersions(String a, String b) {
  final x = parseVersion(a) ?? const [0];
  final y = parseVersion(b) ?? const [0];
  final n = x.length > y.length ? x.length : y.length;
  for (var i = 0; i < n; i++) {
    final p = i < x.length ? x[i] : 0;
    final q = i < y.length ? y[i] : 0;
    if (p != q) return p < q ? -1 : 1;
  }
  return 0;
}

/// What to do on this launch.
class WhatsNewPlan {
  const WhatsNewPlan({this.show = const [], this.writeSeen});

  /// Major releases to announce, newest first. Empty: show nothing.
  final List<ReleaseNote> show;

  /// The version to store as last seen now, or null to store nothing.
  final String? writeSeen;

  @override
  String toString() =>
      'WhatsNewPlan(show: ${[for (final r in show) r.version]}, '
      'writeSeen: $writeSeen)';
}

/// Decides, from three small facts, whether to show notes and what to store.
///
/// - [lastSeen]: the stored version, or null when none is stored.
/// - [onboarded]: setup was finished. With no stored version this tells a
///   fresh install (not onboarded: store the version, show nothing) from an
///   upgrade out of a build that never stored one (onboarded: show).
/// - [switchOn]: the "Show what's new after updates" switch. Off still
///   stores the version, silently.
///
/// Equal or older [current] than [lastSeen] (a downgrade) stores nothing.
WhatsNewPlan planWhatsNew({
  required String current,
  required String? lastSeen,
  required bool onboarded,
  required bool switchOn,
  List<ReleaseNote> releases = kReleaseNotes,
}) {
  final seen = parseVersion(lastSeen) == null ? null : lastSeen;
  if (seen == null && !onboarded) return WhatsNewPlan(writeSeen: current);
  if (seen != null && compareVersions(current, seen) <= 0) {
    return const WhatsNewPlan();
  }
  final unseen = <ReleaseNote>[
    if (switchOn)
      for (final r in releases)
        if (r.major &&
            (seen == null || compareVersions(r.version, seen) > 0) &&
            compareVersions(r.version, current) <= 0)
          r,
  ]..sort((a, b) => compareVersions(b.version, a.version));
  return WhatsNewPlan(show: unseen, writeSeen: current);
}

/// The notes for "What's new" in Settings: the newest release not newer than
/// [current] (major or not), else the newest there is.
ReleaseNote? currentReleaseNote(String current,
    {List<ReleaseNote> releases = kReleaseNotes}) {
  if (releases.isEmpty) return null;
  final sorted = [...releases]
    ..sort((a, b) => compareVersions(b.version, a.version));
  for (final r in sorted) {
    if (compareVersions(r.version, current) <= 0) return r;
  }
  return sorted.first;
}
