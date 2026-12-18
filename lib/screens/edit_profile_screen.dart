import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../services/phone_utils.dart';
import '../widgets/layout.dart';

// Редактирование профиля: имя обязательно, телефон (номер входа) менять нельзя.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _city;

  @override
  void initState() {
    super.initState();
    // В initState context.read разрешён: он один раз читает данные.
    final p = context.read<ProfileProvider>().profile;
    _name = TextEditingController(text: p.name);
    _city = TextEditingController(text: p.city);
  }

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    super.dispose();
  }

  String? _validateName(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Введите имя' : null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<ProfileProvider>();
    provider.update(
      provider.profile.copyWith(
        name: _name.text.trim(),
        city: _city.text.trim(),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AuthProvider>().account;
    final phone = account == null ? '' : formatPhone(account.phone);
    final pad = sidePadding(context, maxWidth: 520);
    return Scaffold(
      appBar: AppBar(title: const Text('Редактировать профиль')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(pad, 16, pad, 24),
          children: [
            TextFormField(
              key: const Key('profile_name'),
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Имя',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: _validateName,
            ),
            const SizedBox(height: 12),
            // Телефон = номер входа, только для чтения.
            TextFormField(
              key: const Key('profile_phone'),
              initialValue: phone,
              readOnly: true,
              enabled: false,
              decoration: const InputDecoration(
                labelText: 'Телефон (номер входа)',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('profile_city'),
              controller: _city,
              decoration: const InputDecoration(
                labelText: 'Город',
                prefixIcon: Icon(Icons.location_city),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              key: const Key('profile_save'),
              onPressed: _save,
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }
}
