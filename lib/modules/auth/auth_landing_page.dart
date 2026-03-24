import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/models/app_role.dart';
import '../../core/models/app_user.dart';
import '../../core/services/auth_api_service.dart';

class AuthLandingPage extends StatelessWidget {
  const AuthLandingPage({
    super.key,
    required this.authApiService,
    required this.onAuthenticated,
  });

  final AuthApiService authApiService;
  final ValueChanged<AppUser> onAuthenticated;

  @override
  Widget build(BuildContext context) {
    return _AuthScaffold(
      child: LoginPage(
        authApiService: authApiService,
        onAuthenticated: onAuthenticated,
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.authApiService,
    required this.onAuthenticated,
  });

  final AuthApiService authApiService;
  final ValueChanged<AppUser> onAuthenticated;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      _showMessage('Заполните e-mail и пароль.');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final AppUser user = await widget.authApiService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (!mounted) return;
      widget.onAuthenticated(user);
    } on AuthApiException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return _AuthCard(
      title: 'Вход',
      buttonLabel: _isSubmitting ? 'Подключение...' : 'Войти',
      onSubmit: _isSubmitting ? null : _submit,
      footer: _AuthFooter(
        text: 'Нет аккаунта?',
        action: 'Регистрация',
        onTap: _isSubmitting
            ? null
            : () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _AuthScaffold(
                      child: RegisterPage(
                        authApiService: widget.authApiService,
                        onAuthenticated: widget.onAuthenticated,
                      ),
                    ),
                  ),
                );
              },
      ),
      fields: [
        _AuthField(
          controller: _emailController,
          hintText: 'Введите e-mail',
          icon: Icons.person_outline,
          keyboardType: TextInputType.emailAddress,
        ),
        _AuthField(
          controller: _passwordController,
          hintText: 'Введите пароль',
          icon: Icons.lock_outline,
          obscureText: true,
        ),
      ],
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({
    super.key,
    required this.authApiService,
    required this.onAuthenticated,
  });

  final AuthApiService authApiService;
  final ValueChanged<AppUser> onAuthenticated;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  AppRole _selectedRole = AppRole.volunteer;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      _showMessage('Заполните все поля регистрации.');
      return;
    }

    final AppRole role = _selectedRole;

    setState(() => _isSubmitting = true);
    try {
      final AppUser user = await widget.authApiService.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text.trim(),
        role: role,
      );
      if (!mounted) return;
      widget.onAuthenticated(user);
    } on AuthApiException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return _AuthCard(
      title: 'Регистрация',
      buttonLabel: _isSubmitting ? 'Создание...' : 'Регистрация',
      onSubmit: _isSubmitting ? null : _submit,
      footer: _AuthFooter(
        text: 'Уже есть аккаунт?',
        action: 'Вход',
        onTap: _isSubmitting ? null : () => Navigator.of(context).pop(),
      ),
      fields: [
        _buildRoleSelector(),
        _AuthField(
          controller: _nameController,
          hintText: _selectedRole == AppRole.volunteer
              ? 'ФИО'
              : 'Название организации',
          icon: Icons.person_outline,
          textInputAction: TextInputAction.next,
        ),
        _AuthField(
          controller: _emailController,
          hintText: 'Введите e-mail',
          icon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
        ),
        _AuthField(
          controller: _phoneController,
          hintText: 'Введите телефон',
          icon: Icons.call_outlined,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
        ),
        _AuthField(
          controller: _passwordController,
          hintText: 'Придумайте пароль',
          icon: Icons.lock_outline,
          obscureText: true,
        ),
      ],
    );
  }

  Widget _buildRoleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Кто вы?',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 10),
        _RoleTile(
          title: _roleLabel(AppRole.volunteer),
          subtitle: '',
          selected: _selectedRole == AppRole.volunteer,
          onTap: () => setState(() => _selectedRole = AppRole.volunteer),
        ),
        const SizedBox(height: 10),
        _RoleTile(
          title: 'Организация',
          subtitle: '',
          selected: _selectedRole == AppRole.organizer,
          onTap: () => setState(() => _selectedRole = AppRole.organizer),
        ),
      ],
    );
  }
}

class _AuthScaffold extends StatelessWidget {
  const _AuthScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06153A),
      body: Stack(
        children: [
          const _AuthBackground(),
          const Positioned.fill(child: _AuthBackgroundBlurLayer()),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthCard extends StatelessWidget {
  const _AuthCard({
    required this.title,
    required this.fields,
    required this.buttonLabel,
    required this.footer,
    required this.onSubmit,
  });

  final String title;
  final List<Widget> fields;
  final String buttonLabel;
  final Widget footer;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 430),
      padding: const EdgeInsets.fromLTRB(34, 42, 34, 30),
      decoration: BoxDecoration(
        color: const Color(0xCC0A224D),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: const Color(0x6696DDF0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 40,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 96),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 44),
          ...fields.expand((field) => [field, const SizedBox(height: 22)]),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.transparent,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                elevation: 0,
              ),
              onPressed: onSubmit,
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFF53B0EE),
                      Color(0xFF78D3DD),
                      Color(0xFF9BEED3),
                    ],
                  ),
                ),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    buttonLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(child: footer),
        ],
      ),
    );
  }
}

class _AuthField extends StatefulWidget {
  const _AuthField({
    required this.controller,
    required this.hintText,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final TextInputAction? textInputAction;

  @override
  State<_AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<_AuthField> {
  late bool _obscureText = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      obscureText: _obscureText,
      textInputAction: widget.textInputAction,
      style: const TextStyle(color: Colors.white),
      cursorColor: Colors.white,
      decoration: InputDecoration(
        prefixIcon: Icon(widget.icon, color: Colors.white70),
        suffixIcon: widget.obscureText
            ? IconButton(
                onPressed: () => setState(() => _obscureText = !_obscureText),
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white38,
                ),
              )
            : null,
        hintText: widget.hintText,
        hintStyle: const TextStyle(color: Color(0xFF777B9D)),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0x55FFFFFF)),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF8EE8D7)),
        ),
      ),
    );
  }
}

class _AuthFooter extends StatelessWidget {
  const _AuthFooter({
    required this.text,
    required this.action,
    required this.onTap,
  });

  final String text;
  final String action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        Text(text, style: const TextStyle(color: Color(0xFF7C809F))),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Text(
            action,
            style: TextStyle(
              color: onTap == null ? Colors.white38 : Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? const Color(0xFF203A6B)
          : const Color(0xFF18294F).withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? const Color(0xFF8DE6D7) : Colors.white54,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFF99A0C4),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthBackground extends StatelessWidget {
  const _AuthBackground();

  static const List<Color> _orbGradient = [
    Color(0xFF5CB8F4),
    Color(0xFF86D6DF),
    Color(0xFF7EEEC7),
    Color(0xFF9EDCF2),
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF081B4D), Color(0xFF041235)],
              ),
            ),
          ),
        ),
        Positioned(
          top: -100,
          left: MediaQuery.of(context).size.width * 0.33,
          child: Transform.rotate(
            angle: -0.68,
            child: Container(
              width: 320,
              height: 900,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(180),
                gradient: const LinearGradient(
                  colors: [
                    Color(0x22171D44),
                    Color(0x55343A75),
                    Color(0x10171D44),
                  ],
                ),
              ),
            ),
          ),
        ),
        const _FloatingOrb(
          alignment: Alignment(-0.92, -0.72),
          size: 126,
          colors: _orbGradient,
        ),
        const _FloatingOrb(
          alignment: Alignment(0.9, -0.92),
          size: 108,
          colors: _orbGradient,
        ),
        const _FloatingOrb(
          alignment: Alignment(0.96, -0.08),
          size: 84,
          colors: _orbGradient,
        ),
        const _FloatingOrb(
          alignment: Alignment(-0.73, 0.23),
          size: 48,
          colors: _orbGradient,
        ),
        const _FloatingOrb(
          alignment: Alignment(0.82, 0.55),
          size: 70,
          colors: _orbGradient,
        ),
        const _FloatingOrb(
          alignment: Alignment(-0.98, 0.9),
          size: 120,
          colors: _orbGradient,
        ),
        ...const [
          _FloatingOrb(
            alignment: Alignment(-0.40, -0.42),
            size: 26,
            colors: [Color(0xB35CB8F4), Color(0xB37EEEC7)],
          ),
          _FloatingOrb(
            alignment: Alignment(0.20, 0.72),
            size: 18,
            colors: [Color(0xB386D6DF), Color(0xB39EDCF2)],
          ),
        ],
      ],
    );
  }
}

class _AuthBackgroundBlurLayer extends StatelessWidget {
  const _AuthBackgroundBlurLayer();

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 2.2, sigmaY: 2.2),
        child: Container(color: const Color(0x0AFFFFFF)),
      ),
    );
  }
}

class _FloatingOrb extends StatelessWidget {
  const _FloatingOrb({
    required this.alignment,
    required this.size,
    required this.colors,
  });

  final Alignment alignment;
  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
            transform: const GradientRotation(math.pi / 5),
          ),
        ),
      ),
    );
  }
}

// ignore: unused_element
Future<AppRole?> _selectRole(
  BuildContext context, {
  required String title,
  required String actionLabel,
}) {
  const List<AppRole> availableRoles = [AppRole.volunteer, AppRole.organizer];
  AppRole selectedRole = AppRole.volunteer;

  return showModalBottomSheet<AppRole>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF161833),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final double maxHeight = MediaQuery.of(context).size.height * 0.78;

          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  24,
                  24,
                  24,
                  32 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Выберите роль, под которой нужно открыть приложение.',
                      style: TextStyle(color: Color(0xFF9EA3C7), height: 1.4),
                    ),
                    const SizedBox(height: 20),
                    for (final role in availableRoles) ...[
                      _RoleTile(
                        title: _roleLabel(role),
                        subtitle: _roleDescription(role),
                        selected: role == selectedRole,
                        onTap: () => setModalState(() => selectedRole = role),
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        onPressed: () =>
                            Navigator.of(context).pop(selectedRole),
                        child: Ink(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF53B0EE),
                                Color(0xFF78D3DD),
                                Color(0xFF9BEED3),
                              ],
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            alignment: Alignment.center,
                            child: Text(
                              actionLabel,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

String _roleLabel(AppRole role) {
  return switch (role) {
    AppRole.volunteer => 'Волонтёр',
    AppRole.organizer => 'Организатор',
    AppRole.admin => 'Администратор',
  };
}

String _roleDescription(AppRole role) {
  return switch (role) {
    AppRole.volunteer => 'Участие в мероприятиях, часы и отзывы.',
    AppRole.organizer => 'Управление организациями, событиями и заявками.',
    AppRole.admin => 'Модерация платформы и контроль справочников.',
  };
}
