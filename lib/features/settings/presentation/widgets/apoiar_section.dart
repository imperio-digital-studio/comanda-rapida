import 'package:flutter/material.dart';
import 'package:qr/qr.dart';
import 'package:url_launcher/url_launcher.dart';

/// Área fixa de doação da Comanda Eletrônica Grátis (Império Digital).
///
/// Campanha ÚNICA da Império Digital (a mesma de todos os nossos apps):
/// o botão abre a página da campanha e o QR Code leva para o mesmo
/// endereço, para doar apontando a câmera de outro celular.
/// Nenhuma função do app fica travada atrás de doação.
class ApoiarSection extends StatelessWidget {
  const ApoiarSection({super.key});

  static const _campanha =
      'https://www.doativa.com/ajude-a-manter-o-orcamento-rapido-gratis-para-autonomos';

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apoiar o app ❤️',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Este app é grátis, sem mensalidade e sem propaganda, e '
              'nenhuma função fica travada. Se ele ajuda seu negócio, '
              'considere apoiar a Império Digital com R\$5, R\$10, R\$15 '
              'ou outro valor. É uma campanha só, que mantém todos os '
              'nossos apps gratuitos. Deus abençoe!',
            ),
            const SizedBox(height: 12),
            Center(
              child: Column(
                children: [
                  _QrCodeView(data: _campanha, size: 180),
                  const SizedBox(height: 6),
                  const Text(
                    'Aponte a câmera de outro celular para doar',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => launchUrl(
                Uri.parse(_campanha),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.favorite),
              label: const Text('Apoiar a Império Digital'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Desenha [data] como QR Code, com a margem branca que o padrão pede.
/// O desenho é feito no próprio aparelho: funciona sem internet.
class _QrCodeView extends StatelessWidget {
  _QrCodeView({super.key, required this.data, this.size = 180})
    : _image = QrImage(
        QrCode(
          payload: QrPayload.fromString(data),
          errorCorrectLevel: QrErrorCorrectLevel.low,
        ),
      );

  final String data;
  final double size;
  final QrImage _image;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'QR Code para apoiar a Império Digital',
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _QrPainter(_image)),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.image);

  final QrImage image;

  @override
  void paint(Canvas canvas, Size size) {
    const quiet = 4; // módulos de margem branca, como o padrão pede
    final count = image.moduleCount;
    final cell = size.shortestSide / (count + quiet * 2);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final dark = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    final path = Path();
    for (var row = 0; row < count; row++) {
      for (var col = 0; col < count; col++) {
        if (image.isDark(row, col)) {
          path.addRect(
            Rect.fromLTWH(
              (col + quiet) * cell,
              (row + quiet) * cell,
              cell + 0.5,
              cell + 0.5,
            ),
          );
        }
      }
    }
    canvas.drawPath(path, dark);
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.image != image;
}
