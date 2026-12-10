import 'package:url_launcher/url_launcher.dart';

/// Abre [link] no navegador externo, aceitando apenas `http`/`https`.
///
/// O link da obra é cadastrado por curadores e vem do servidor: sem esta
/// checagem, um valor como `intent://...`, `tel:` ou `file:` seria repassado
/// ao sistema operacional. Retorna `false` se o link foi recusado ou não abriu.
Future<bool> openExternalLink(String link) async {
  final uri = Uri.tryParse(link.trim());
  if (uri == null || !uri.hasAuthority) return false;
  final scheme = uri.scheme.toLowerCase();
  if (scheme != 'https' && scheme != 'http') return false;
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
