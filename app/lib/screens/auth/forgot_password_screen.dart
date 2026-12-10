import 'package:material_ui/material_ui.dart';

import '../../services/auth_service.dart';
import '../../widgets/common.dart';

/// Mot de passe oublié : Firebase envoie un lien de réinitialisation par e-mail.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_emailCtrl.text.contains('@')) {
      showSnack(context, 'Saisissez un e-mail valide', error: true);
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthService.resetPassword(_emailCtrl.text);
      if (!mounted) return;
      showSnack(context, 'E-mail envoyé ! Consultez votre boîte de réception.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showSnack(context, AuthService.errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mot de passe oublié')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.mark_email_unread_outlined, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Saisissez l\'adresse e-mail de votre compte. Vous recevrez un lien pour choisir un nouveau mot de passe.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.alternate_email_rounded)),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loading ? null : _send,
              child: _loading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : const Text('Envoyer le lien'),
            ),
          ],
        ),
      ),
    );
  }
}
