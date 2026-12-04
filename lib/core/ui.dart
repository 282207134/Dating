import 'package:flutter/material.dart';

import 'state.dart';

const inkRed = Color(0xfff43954);
const coral = Color(0xffed3c2d);
const aqua = Color(0xff32ddba);
const sky = Color(0xff20b9ef);
const actionGradient = LinearGradient(colors: [coral, Color(0xffec396d)]);

extension DatingColors on BuildContext {
  bool get dark => Theme.of(this).brightness == Brightness.dark;
  Color get paper => Theme.of(this).scaffoldBackgroundColor;
  Color get ink => dark ? Colors.white : const Color(0xff171717);
  Color get muted => dark ? const Color(0xffb2b2b2) : const Color(0xff777777);
  Color get field => dark ? const Color(0xff242424) : const Color(0xfff6f6f6);
  Color get panel => dark ? const Color(0xff282828) : const Color(0xffeeeeee);
  Color get divider => dark ? const Color(0xff343434) : const Color(0xffeeeeee);
}

Widget media(
  String name, {
  BoxFit fit = BoxFit.cover,
  Alignment alignment = Alignment.center,
}) => Image.asset('assets/media/$name', fit: fit, alignment: alignment);

class Portrait extends StatelessWidget {
  const Portrait(this.name, this.size, {super.key});
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ClipOval(child: media(name, alignment: const Alignment(0, -0.3))),
  );
}

class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions = const [],
    this.back = true,
    this.tab,
    this.footer,
    this.header,
  });

  final Widget body;
  final String? title;
  final List<Widget> actions;
  final bool back;
  final int? tab;
  final Widget? footer;
  final Widget? header;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        ?(header ??
            (title == null
                ? null
                : TopBar(title!, actions: actions, back: back))),
        Expanded(child: body),
        ?footer,
        if (tab != null) MainNav(tab!),
      ],
    ),
  );
}

class TopBar extends StatelessWidget {
  const TopBar(
    this.title, {
    super.key,
    this.actions = const [],
    this.back = true,
  });
  final String title;
  final List<Widget> actions;
  final bool back;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 72,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 82),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'Roboto', fontSize: 15),
          ),
        ),
        if (back)
          Positioned(
            left: 12,
            child: IconButton(
              onPressed: () => context.back(),
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back, size: 21),
            ),
          ),
        if (actions.isNotEmpty)
          Positioned(
            right: 10,
            child: Row(mainAxisSize: MainAxisSize.min, children: actions),
          ),
      ],
    ),
  );
}

class MainNav extends StatelessWidget {
  const MainNav(this.selected, {super.key, this.onPhoto = false});
  final int selected;
  final bool onPhoto;
  static const tabs = [
    Screen.discover,
    Screen.community,
    Screen.chats,
    Screen.profile,
  ];
  static const icons = [
    Icons.home_rounded,
    Icons.public,
    Icons.chat_bubble_rounded,
    Icons.person_rounded,
  ];
  static const labels = ['Discover', 'All', 'Chat', 'Profile'];

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: onPhoto ? Colors.black : context.paper,
    child: SizedBox(
      height: 66,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 23),
        child: Row(
          children: List.generate(
            tabs.length,
            (i) => Expanded(
              child: IconButton(
                tooltip: labels[i],
                onPressed: i == selected ? null : () => context.start(tabs[i]),
                disabledColor: inkRed,
                color: onPhoto ? Colors.white : context.muted,
                icon: Icon(icons[i], size: 27),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.text,
    this.onPressed, {
    super.key,
    this.outline = false,
    this.height = 48,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool outline;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: height,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height),
        border: outline ? Border.all(color: inkRed) : null,
        gradient: outline ? null : actionGradient,
      ),
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: outline ? inkRed : Colors.white,
          disabledForegroundColor: Colors.white54,
          shape: const StadiumBorder(),
          padding: EdgeInsets.symmetric(horizontal: height < 32 ? 4 : 12),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: TextStyle(
            fontSize: height < 32 ? 10 : 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ),
  );
}

class RoundAction extends StatelessWidget {
  const RoundAction(
    this.icon,
    this.onTap, {
    super.key,
    this.color = inkRed,
    this.label = '',
    this.size = 48,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final Color color;
  final String label;
  final double size;
  final bool active;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Material(
      color: color,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        tooltip: label.isEmpty ? null : label,
        onPressed: onTap,
        icon: Icon(
          icon,
          size: size * .47,
          color: active ? inkRed : Colors.white,
        ),
      ),
    ),
  );
}

class PillField extends StatelessWidget {
  const PillField(
    this.label, {
    super.key,
    this.controller,
    this.initialValue,
    this.validator,
    this.keyboard,
    this.obscure = false,
    this.onChanged,
    this.onTap,
    this.trailing,
  });

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboard;
  final bool obscure;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: BorderSide.none,
    );
    return TextFormField(
      controller: controller,
      initialValue: initialValue,
      validator: validator,
      keyboardType: keyboard,
      obscureText: obscure,
      onChanged: onChanged,
      onTap: onTap,
      readOnly: onTap != null,
      style: TextStyle(color: context.ink, fontSize: 15),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: TextStyle(color: context.muted, fontSize: 15),
        suffixIcon: trailing,
        filled: true,
        fillColor: context.field,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 30,
          vertical: 13,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: inkRed),
        ),
        errorStyle: const TextStyle(fontSize: 10),
      ),
    );
  }
}

class Tag extends StatelessWidget {
  const Tag(
    this.label, {
    super.key,
    this.selected = false,
    this.white = false,
    this.onTap,
  });

  final String label;
  final bool selected;
  final bool white;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? inkRed
        : white
        ? Colors.white
        : context.muted;
    return InkWell(
      onTap: onTap,
      customBorder: const StadiumBorder(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: ShapeDecoration(
          shape: StadiumBorder(side: BorderSide(color: color)),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 10, height: 1.45, color: color),
        ),
      ),
    );
  }
}

Widget heading(String value) => Text(
  value,
  style: const TextStyle(
    fontFamily: 'Roboto',
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 1.43,
    color: inkRed,
  ),
);

Widget note(BuildContext context, String value, {TextAlign? align}) => Text(
  value,
  textAlign: align,
  style: TextStyle(fontSize: 13, color: context.muted, height: 1.48),
);

Widget link(String text, VoidCallback press) => TextButton(
  onPressed: press,
  style: TextButton.styleFrom(
    foregroundColor: null,
    padding: const EdgeInsets.symmetric(horizontal: 8),
  ),
  child: Text(
    text,
    style: const TextStyle(fontSize: 12, decoration: TextDecoration.underline),
  ),
);

void feedback(BuildContext context, String text) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(duration: const Duration(seconds: 2), content: Text(text)),
    );
}
