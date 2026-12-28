import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Área fixa de doação da Comanda Rápida (Império Digital).
/// Nenhuma função do app fica travada atrás de doação.
class ApoiarSection extends StatelessWidget {
  const ApoiarSection({super.key});

  static const _campanha = 'https://www.doativa.com/ajude-a-manter-a-comanda-rapida-gratis-para-lanchonetes';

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
              'A Comanda Rápida é grátis, sem mensalidade e sem propaganda. '
              'Se ela ajuda seu negócio, considere apoiar com R\$5, R\$10 '
              'ou R\$15 para manter o projeto vivo. Deus abençoe!',
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => launchUrl(
                Uri.parse(_campanha),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.favorite),
              label: const Text('Apoiar a Comanda Rápida'),
            ),
          ],
        ),
      ),
    );
  }
}
