/// Owner decisions and user-facing wording for the usage summary and the
/// feedback ask. Each is a single constant so it can be flipped or reworded
/// in one place.
library;

/// Whether the on-device usage counter is on until the shopkeeper turns it
/// off ("Stop counting"). Owner decision: on from first launch.
const bool kUsageCountingDefaultOn = true;

/// Whether the one-time disclosure line ([kUsageDisclosureText]) is shown.
const bool kUsageFirstRunDisclosure = true;

/// The one-time, non-modal disclosure (SnackBar). Shown to new installs and
/// to existing installs upgrading to this version alike: it is keyed on
/// "disclosure shown" being absent from the usage box.
const kUsageDisclosureText =
    'A Comanda Eletrônica Grátis conta quais funções você usa. As contagens ficam neste aparelho '
    'e nos seus backups, a menos que você escolha enviar. Veja elas ou desligue a contagem em Uso '
    'resumo.';

/// Action label on the disclosure; opens the feedback & usage screen.
const kUsageDisclosureAction = 'Resumo de uso';

/// Title of the feedback & usage screen.
const kUsageScreenTitle = 'Opinião e resumo de uso';

/// Instruction at the top of the feedback & usage screen.
const kFeedbackInstruction =
    "Escolha a função que você quer que a gente melhore e conte o que falta. "
    'Envie só os detalhes de uso ligados a ela.';

/// Friendly offline-first line shown under the instruction (UI only; never
/// part of the sent text).
const kOfflineFirstLine =
    'A Comanda Eletrônica Grátis funciona offline primeiro. Design baseado em texto e funções que funcionam '
    'sem internet são sempre nossa maior prioridade.';

/// Shorter form of [kOfflineFirstLine] used on the timed ask.
const kOfflineFirstShortLine = 'A Comanda Eletrônica Grátis funciona offline primeiro.';

/// Under the counts on the Usage summary screen (UI only, not sent):
/// popping back to a screen counts it again.
const kUsageScreenCountsNote = 'Contagens de tela são vezes que a tela foi mostrada.';

/// Under "Stop counting" while it is on.
const kUsageCountingOffNote =
    'A contagem está desligada. Suas contagens anteriores são mantidas. O mesmo interruptor é Contagem de uso '
    'em Funções.';

/// Question above the feature-area choices.
const kFeedbackAreaQuestion = 'Que parte da Comanda Eletrônica Grátis devemos melhorar?';

/// The single question of the timed ask (a SnackBar after a receipt is
/// closed, see `UsageAskController`).
const kFeedbackAskText = "Qual é a única coisa que você mudaria na Comanda Eletrônica Grátis?";

/// Action on the timed ask; opens the feedback & usage screen.
const kFeedbackAskAction = 'Conte para a gente';

/// Support screen row.
const kFeedbackSupportRowTitle = 'Enviar opinião e uso';
const kFeedbackSupportRowSubtitle =
    'Conte o que melhorar e veja o que é contado';

/// Longest message the shopkeeper can type.
const kFeedbackMessageMaxLength = 500;

/// Where a summary is sent — only ever by the shopkeeper, through WhatsApp
/// or their mail app (the app itself never sends anything).
const kUsageWhatsAppNumber = '9779802850777';
const kUsageEmailAddress = 'mail@brandbuilder.com.np';
const kUsageEmailSubject = 'Resumo de uso da Comanda Eletrônica Grátis';

/// wa.me links longer than this go to the share sheet as a .txt file
/// instead (some WhatsApp builds and browsers truncate long links).
const kWhatsAppMaxUrlLength = 2000;

/// File name of the .txt handed to the share sheet.
const kUsageSummaryFileName = 'open-pos-usage-summary.txt';

/// Shown (with the summary copied to the clipboard) when WhatsApp or the
/// mail app did not open.
const kUsageWhatsAppUnavailable =
    "O WhatsApp não abriu. O resumo foi copiado. Envie no WhatsApp para "
    '+977 9802850777.';
const kUsageEmailUnavailable =
    "Nenhum app de e-mail abriu. O resumo foi copiado. Envie por e-mail para "
    '$kUsageEmailAddress.';

/// Shown when a long summary went to the share sheet as a .txt file.
const kUsageSharedAsFileHint =
    'O resumo é longo demais para um link de WhatsApp, então foi compartilhado como '
    'arquivo. Envie no WhatsApp para +977 9802850777 ou por e-mail para '
    '$kUsageEmailAddress.';

/// Heading of the live preview. The email adds only the fixed subject.
const kUsagePreviewHeading =
    'Prévia: o texto que será enviado (assunto do e-mail: '
    '"$kUsageEmailSubject")';
