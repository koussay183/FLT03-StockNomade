import 'package:material_ui/material_ui.dart';

import '../../models/user_profile.dart';
import '../../services/firestore_service.dart';
import '../../widgets/common.dart';

/// Modification du profil du vendeur (enregistré dans users/{uid}).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.db, required this.profile});

  final FirestoreService db;
  final UserProfile profile;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.profile.fullName);
  late final _shopCtrl = TextEditingController(text: widget.profile.shopName);
  late final _phoneCtrl = TextEditingController(text: widget.profile.phone);
  late final _zoneCtrl = TextEditingController(text: widget.profile.zone);
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_nameCtrl, _shopCtrl, _phoneCtrl, _zoneCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.db.updateProfile(UserProfile(
        uid: widget.profile.uid,
        fullName: _nameCtrl.text.trim(),
        shopName: _shopCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        zone: _zoneCtrl.text.trim(),
        email: widget.profile.email,
      ));
      if (!mounted) return;
      showSnack(context, 'Profil mis à jour');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showSnack(context, cleanError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Nom et prénom', prefixIcon: Icon(Icons.person_outline)),
              validator: (v) => (v == null || v.trim().length < 3) ? 'Nom trop court' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _shopCtrl,
              decoration: const InputDecoration(labelText: 'Nom du commerce', prefixIcon: Icon(Icons.storefront_outlined)),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Téléphone', prefixIcon: Icon(Icons.phone_outlined)),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _zoneCtrl,
              decoration: const InputDecoration(
                labelText: 'Zone de vente habituelle',
                hintText: 'ex. Marché central de Sousse',
                prefixIcon: Icon(Icons.place_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              initialValue: widget.profile.email,
              enabled: false,
              decoration: const InputDecoration(labelText: 'E-mail (non modifiable)', prefixIcon: Icon(Icons.mail_outline)),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
