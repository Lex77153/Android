import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../services/auth_service.dart';
import '../services/phone_utils.dart';
import '../theme/app_theme.dart';
import '../widgets/language_sheet.dart';
import '../widgets/phone_formatter.dart';

// Экран входа в стиле госприложения: белый экран, иконка, номер телефона
// с маской +7 (7XX) XXX-XX-XX, пароль, сообщение об ошибке.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

// Что не так со входом (текст — в ARB).
enum _LoginError { phoneFormat, wrongCredentials }

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  // Какая ошибка показана; текст подбирается по языку при каждой отрисовке.
  _LoginError? _error;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    // Сначала проверяем формат номера, потом пару номер + пароль.
    if (normalizePhone(_phone.text) == null) {
      setState(() => _error = _LoginError.phoneFormat);
      return;
    }
    // read: это обработчик нажатия, а не build.
    final ok = context.read<AuthProvider>().login(_phone.text, _password.text);
    // При успехе приложение само покажет главный экран.
    if (!ok) setState(() => _error = _LoginError.wrongCredentials);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    final language = LocaleProvider.nativeName(
      context.watch<LocaleProvider>().locale,
    );
    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        key: const Key('login_language_button'),
                        onPressed: () => showLanguageSheet(context),
                        icon: const Icon(Icons.language, size: 20),
                        label: Text(language),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          'assets/icon/app_icon.png',
                          width: 88,
                          height: 88,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.location_on,
                            size: 88,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l.loginTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l.loginSubtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      key: const Key('login_phone'),
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      inputFormatters: const [PhoneInputFormatter()],
                      decoration: InputDecoration(
                        labelText: l.phoneLabel,
                        hintText: l.phoneHint,
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('login_password'),
                      controller: _password,
                      obscureText: _hidePassword,
                      onSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: l.passwordLabel,
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _hidePassword
                              ? l.showPassword
                              : l.hidePassword,
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        switch (_error!) {
                          _LoginError.phoneFormat => l.errorPhoneFormat,
                          _LoginError.wrongCredentials =>
                            l.errorWrongCredentials,
                        },
                        key: const Key('login_error'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: scheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('login_button'),
                      onPressed: _submit,
                      child: Text(l.loginButton),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      l.demoAccountsHint,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final a in AuthService.accounts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              backgroundColor: AppColors.tileColor(
                                scheme.brightness,
                              ),
                              child: Icon(
                                Icons.person_outline,
                                color: scheme.primary,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              a.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              formatPhone(a.phone),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => setState(() {
                              _phone.text = formatPhone(a.phone);
                              _password.text = a.password;
                              _error = null;
                            }),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
