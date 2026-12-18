import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/profile_provider.dart';
import '../widgets/layout.dart';

// Редактирование профиля: имя обязательно, телефон в формате +7XXXXXXXXXX.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _city;

  @override
  void initState() {
    super.initState();
    // В initState context.read разрешён: он один раз читает данные.
    final p = context.read<ProfileProvider>().profile;
    _name = TextEditingController(text: p.name);
    _phone = TextEditingController(text: p.phone);
    _city = TextEditingController(text: p.city);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _city.dispose();
    super.dispose();
  }

  String? _validateName(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Введите имя' : null;

  String? _validatePhone(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return null; // телефон необязателен
    return RegExp(r'^\+7\d{10}$').hasMatch(text)
        ? null
        : 'Формат: +7XXXXXXXXXX';
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<ProfileProvider>();
    provider.update(
      provider.profile.copyWith(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        city: _city.text.trim(),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
            TextFormField(
              key: const Key('profile_phone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Телефон',
                hintText: '+77001234567',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: _validatePhone,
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
