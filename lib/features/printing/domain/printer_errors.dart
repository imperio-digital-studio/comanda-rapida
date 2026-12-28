import 'package:flutter/services.dart' show PlatformException;

const kRepairPrinterNote = 'Pareie esta impressora de novo neste aparelho.';

/// Turns a driver failure into something a shopkeeper can act on.
///
/// The platform channels hand back SDK error names and Java/Swift exception
/// text, which says nothing useful behind a counter. Anything unrecognised
/// falls through with its original text rather than being swallowed.
String friendlyPrinterError(Object error, {required String printerName}) {
  final raw = error is PlatformException
      ? '${error.code} ${error.message ?? ''}'
      : error.toString();

  // A saved address from another platform (e.g. a restored Android MAC on
  // iOS) is not a valid remoteId here.
  if (raw.contains('invalid remoteId')) return kRepairPrinterNote;
  final known = _match(raw);
  if (known != null) return '$printerName: $known';
  return '$printerName: ${error is PlatformException ? error.message ?? error.code : error}';
}

String? _match(String raw) {
  // Channel-level failures raised by our own bridges.
  if (raw.contains('bluetooth_off')) {
    return 'Bluetooth está desligado';
  }
  if (raw.contains('permission_denied')) {
    return 'Permissão de Bluetooth não concedida';
  }
  if (raw.contains('bluetooth_unavailable')) {
    return 'Este aparelho não tem Bluetooth';
  }

  // Star StarXpand SDK error types (same names on Android and iOS).
  if (raw.contains('NotFound')) {
    return 'Impressora não achada — confira se está ligada, pareada e no alcance';
  }
  if (raw.contains('InUse')) {
    return 'Impressora ocupada — outro aparelho ou app está conectado nela';
  }
  if (raw.contains('Communication') || raw.contains('IOException')) {
    return 'Conexão com a impressora perdida — chegue mais perto e tente de novo';
  }
  if (raw.contains('Unprintable')) {
    return 'A impressora não consegue imprimir — confira o rolo de papel e se a tampa está fechada';
  }
  if (raw.contains('DeviceHasError')) {
    return 'A impressora relata um erro — confira papel, tampa e qualquer atolamento';
  }
  if (raw.contains('Unsupported')) {
    return 'Este modelo de impressora não é suportado pelo driver Star';
  }

  // Classic-Bluetooth socket failures surface as plain IO text.
  if (raw.contains('read failed') ||
      raw.contains('socket might closed') ||
      raw.contains('Connection refused')) {
    return 'Não foi possível abrir a conexão com a impressora — desligue e ligue a impressora, depois tente de novo';
  }
  return null;
}
