import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/state.dart';
import '../core/ui.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, this.hold = false});
  final bool hold;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    if (!widget.hold) {
      Future<void>.delayed(const Duration(milliseconds: 1100), () {
        if (mounted) context.start(Screen.welcome);
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [coral, Color(0xffeb3b69)],
        ),
      ),
      child: Center(
        child: SizedBox.square(dimension: 80, child: media('logo.png')),
      ),
    ),
  );
}

class IntroPage extends StatelessWidget {
  const IntroPage({super.key, this.makeProfile = false});
  final bool makeProfile;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(
      builder: (context, size) => ListView(
        padding: EdgeInsets.fromLTRB(
          30,
          makeProfile ? 118 : (size.maxHeight - 429).clamp(24, 380).toDouble(),
          30,
          36,
        ),
        children: [
          heading(
            makeProfile
                ? 'No more\nlonely days!\nGet coupled'
                : 'Find your\nPerfect match\nToday',
          ),
          const SizedBox(height: 12),
          note(
            context,
            makeProfile
                ? 'Dating app where you can find\ngenuine matches. Whether you want\nto make meaningful connections,\nchat and meet new friends,'
                : 'We know, finding love can be hard.\nWe think it should not be',
          ),
          SizedBox(
            height: makeProfile
                ? (size.maxHeight - 458).clamp(32, 320).toDouble()
                : 38,
          ),
          if (makeProfile)
            ActionButton(
              'Make a profile',
              () => context.open(Screen.fillProfile),
            )
          else ...[
            ActionButton('Login', () => context.open(Screen.login)),
            const SizedBox(height: 19),
            ActionButton(
              'Sign Up',
              () => context.open(Screen.signUp),
              outline: true,
            ),
          ],
        ],
      ),
    ),
  );
}

class AuthPage extends StatefulWidget {
  const AuthPage(this.screen, {super.key});
  final Screen screen;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final surname = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final otp = TextEditingController();

  @override
  void dispose() {
    for (final controller in [name, surname, email, password, otp]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? requiredValue(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;

  String? validateEmail(String? value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '')
      ? null
      : 'Enter a valid email address';

  String? validatePassword(String? value) =>
      (value?.length ?? 0) < 6 ? 'Use at least 6 characters' : null;

  void submit() {
    if (widget.screen == Screen.otp) {
      if (otp.text != '356180') {
        feedback(context, 'Enter the demo code, 356180');
        return;
      }
    } else if (!form.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    switch (widget.screen) {
      case Screen.login:
        context.start(Screen.discover);
      case Screen.forgot:
        context.open(Screen.reset);
      case Screen.reset:
        context.start(Screen.login);
      case Screen.signUp:
        context.dating.change(() {
          context.dating.profile['Name'] =
              '${name.text.trim()} ${surname.text.trim()}';
          context.dating.profile['Email'] = email.text.trim();
        });
        context.open(Screen.otp);
      case Screen.otp:
        context.open(Screen.makeProfile);
      default:
        throw StateError('Unknown auth screen');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screen = widget.screen;
    final (title, headline, button) = switch (screen) {
      Screen.login => ('Login', 'Log into\nyour account', 'Login'),
      Screen.forgot => ('Forgot Password', 'Forgot\nPassword?', 'Send'),
      Screen.reset => ('Reset', 'Reset your\nPassword', 'Reset Password'),
      Screen.signUp => ('Sign Up', 'Create an\naccount', 'Sign Up'),
      _ => ('OTP', 'Please enter\nOTP', 'Confirm'),
    };

    final fields = <Widget>[
      if (screen == Screen.forgot)
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: note(
            context,
            'Please enter your email address and\nwe will send your password by email.',
          ),
        ),
      if (screen == Screen.reset)
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: note(context, 'Please enter your new password'),
        ),
      if (screen == Screen.signUp) ...[
        PillField('First Name', controller: name, validator: requiredValue),
        const SizedBox(height: 15),
        PillField('Last Name', controller: surname, validator: requiredValue),
        const SizedBox(height: 15),
      ],
      if ({Screen.login, Screen.forgot, Screen.signUp}.contains(screen))
        PillField(
          'Email',
          controller: email,
          keyboard: TextInputType.emailAddress,
          validator: validateEmail,
        ),
      if ({Screen.login, Screen.signUp, Screen.reset}.contains(screen)) ...[
        if (screen != Screen.reset) const SizedBox(height: 15),
        PillField(
          'Password',
          controller: password,
          obscure: true,
          validator: validatePassword,
        ),
      ],
      if (screen == Screen.reset || screen == Screen.signUp) ...[
        const SizedBox(height: 15),
        PillField(
          screen == Screen.signUp ? 'Re enter Password' : 'Confirm Password',
          obscure: true,
          validator: (value) =>
              value == password.text ? null : 'Passwords must match',
        ),
      ],
      if (screen == Screen.login)
        Align(
          alignment: Alignment.centerLeft,
          child: link('Forgot  password?', () => context.open(Screen.forgot)),
        ),
      if (screen == Screen.otp) ...[
        _OtpField(otp),
        const SizedBox(height: 20),
        Center(
          child: link(
            'Resend OTP',
            () => feedback(context, 'Demo code: 356180'),
          ),
        ),
      ],
    ];
    return PageScaffold(
      title: title,
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(30, 17, 30, 24),
          children: [
            heading(headline),
            const SizedBox(height: 23),
            ...fields,
            SizedBox(
              height: switch (screen) {
                Screen.login => 30,
                Screen.otp => 24,
                _ => 40,
              },
            ),
            ActionButton(button, submit),
            if (screen == Screen.login) ...[
              const SizedBox(height: 42),
              Row(
                children: [
                  Expanded(child: Divider(color: context.divider)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15),
                    child: Text('or', style: TextStyle(fontSize: 17)),
                  ),
                  Expanded(child: Divider(color: context.divider)),
                ],
              ),
              const SizedBox(height: 42),
              ActionButton(
                'Sign Up with Email',
                () => context.open(Screen.signUp),
                outline: true,
              ),
            ],
            if (screen == Screen.signUp)
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: note(
                  context,
                  'by Sign up you are agree with our\nterms & condition of use',
                  align: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
      footer: switch (screen) {
        Screen.login => Center(
          child: link(
            'Term of use & Privacy policy',
            () => showInformation(context, 'Term of use & Privacy policy'),
          ),
        ),
        Screen.signUp => Center(
          child: link(
            'Already have account? Login',
            () => context.start(Screen.login),
          ),
        ),
        _ => null,
      },
    );
  }
}

class _OtpField extends StatelessWidget {
  const _OtpField(this.controller);
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: Stack(
      children: [
        ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              6,
              (i) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.field,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        i < value.text.length ? value.text[i] : '356180'[i],
                        style: TextStyle(
                          color: i < value.text.length ? inkRed : context.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        TextField(
          controller: controller,
          autofillHints: const [AutofillHints.oneTimeCode],
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          style: const TextStyle(color: Colors.transparent),
          cursorColor: Colors.transparent,
          decoration: const InputDecoration(border: InputBorder.none),
          textAlign: TextAlign.center,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
        ),
      ],
    ),
  );
}

Future<void> showInformation(
  BuildContext context,
  String title, [
  String? message,
]) => showDialog<void>(
  context: context,
  builder: (dialog) => AlertDialog(
    title: Text(title),
    content: Text(message ?? 'This screen is part of the local Dating demo.'),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(dialog),
        child: const Text('OK'),
      ),
    ],
  ),
);
