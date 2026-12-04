import 'package:flutter/material.dart';

import '../core/state.dart';
import '../core/ui.dart';
import 'auth.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  static const activity = [
    (rickyPerson, 'Liked you photos', 'Today'),
    (Person('Alisia Marcus', '3a6603a2.png'), 'Like your post', '2 Hour ago'),
    (kyara, 'Like your photo', '6 Hour ago'),
    (Person('Kia Jain', '32d3fa5d.png'), 'Liked you photos', '1 Day ago'),
    (Person('Nayra Jolly', 'd935385b.png'), 'Like your photo', '3 Days ago'),
  ];
  static const matches = [
    Person('Ananya Jolly', 'db9fe62a.png'),
    Person('Janiffer Calbo', '9998aacb.png'),
    Person('Clovia Core', '51261ce3.png'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.dating;
    return PageScaffold(
      title: 'Notifications',
      tab: 2,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        children: [
          for (final (person, description, time) in activity)
            PersonRow(
              person,
              description,
              trailing: Text(
                time,
                style: TextStyle(color: context.muted, fontSize: 9),
              ),
              onTap: () {
                state.select(person);
                context.open(Screen.discoverDetail);
              },
            ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Match Request',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ),
          for (final person in matches)
            PersonRow(
              person,
              state.requests.contains(person.name)
                  ? 'Request accepted'
                  : 'Send you Request',
              trailing: SizedBox(
                width: 56,
                child: state.requests.contains(person.name)
                    ? const Icon(Icons.check_circle, color: aqua, size: 23)
                    : ActionButton(
                        'Accept',
                        () =>
                            state.change(() => state.requests.add(person.name)),
                        height: 25,
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

class PersonRow extends StatelessWidget {
  const PersonRow(
    this.person,
    this.description, {
    super.key,
    this.trailing,
    this.onTap,
  });

  final Person person;
  final String description;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      height: 75,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.divider)),
      ),
      child: Row(
        children: [
          Portrait(person.photo, 50),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  person.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Roboto',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: context.muted),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 6), trailing!],
        ],
      ),
    ),
  );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.dating;
    return PageScaffold(
      title: 'Setting',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          Material(
            color: context.field,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.open(Screen.pro),
              child: const SizedBox(
                height: 94,
                child: Center(child: ProLogo(compact: true)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const _Section('Account Setting'),
          _SettingRow(
            'Basic info',
            onTap: () => context.open(Screen.basicInfo),
          ),
          const _Section('Notifications'),
          _SettingRow(
            'Email',
            checked: state.emailNotifications,
            onChanged: (value) =>
                state.change(() => state.emailNotifications = value),
          ),
          _SettingRow(
            'Push Notifications',
            onTap: () => context.open(Screen.pushNotifications),
          ),
          const _Section('Contact Us'),
          _SettingRow(
            'Help & support',
            onTap: () => showInformation(context, 'Help & support'),
          ),
          const _Section('Legal'),
          for (final label in [
            'Privacy Policy',
            'Terms of Service',
            'Licences',
          ])
            _SettingRow(label, onTap: () => showInformation(context, label)),
          _SettingRow(
            'Restore purchases',
            onTap: () => feedback(context, 'No demo purchases to restore'),
          ),
          const SizedBox(height: 30),
          const _Section('Appearance'),
          _SettingRow(
            'Dark mode',
            checked: state.theme == ThemeMode.dark,
            onChanged: (value) => state.change(
              () => state.theme = value ? ThemeMode.dark : ThemeMode.light,
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 2),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        fontFamily: 'Roboto',
      ),
    ),
  );
}

class _SettingRow extends StatelessWidget {
  const _SettingRow(
    this.label, {
    this.detail,
    this.value,
    this.checked,
    this.onChanged,
    this.onTap,
  });

  final String label;
  final String? detail;
  final String? value;
  final bool? checked;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: checked == null ? onTap : () => onChanged?.call(!checked!),
    child: Container(
      constraints: BoxConstraints(minHeight: detail == null ? 46 : 65),
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: detail == null ? 13 : 15,
                    fontFamily: 'Roboto',
                    fontWeight: detail == null
                        ? FontWeight.w400
                        : FontWeight.w500,
                  ),
                ),
                if (detail != null)
                  Text(
                    detail!,
                    style: TextStyle(color: context.muted, fontSize: 11),
                  ),
              ],
            ),
          ),
          if (checked != null)
            Checkbox(
              value: checked,
              onChanged: (value) => onChanged?.call(value ?? false),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(2),
              ),
            )
          else if (value != null)
            Flexible(
              child: Text(
                value!,
                textAlign: TextAlign.end,
                style: const TextStyle(fontSize: 12),
              ),
            )
          else
            Icon(Icons.chevron_right, size: 19, color: context.muted),
        ],
      ),
    ),
  );
}

class BasicInfoPage extends StatelessWidget {
  const BasicInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.dating;
    const fields = {
      'Name': 'Name',
      'Phone Number': 'Phone',
      'Email': 'Email',
      'Birthday': 'Date of Birth',
      'Gender': 'Gender',
      'Location': 'Location',
    };
    return PageScaffold(
      title: 'Basic info',
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          for (final item in fields.entries)
            _SettingRow(
              item.key,
              value: state.profile[item.value],
              onTap: () => context.open(Screen.editProfile),
            ),
          const SizedBox(height: 54),
          note(
            context,
            'You can remember your password, as you will need to sign back in.',
            align: TextAlign.center,
          ),
          const SizedBox(height: 30),
          ActionButton('Log out', () => context.start(Screen.welcome)),
          const SizedBox(height: 14),
          Center(
            child: link('Forgot password?', () => context.open(Screen.forgot)),
          ),
        ],
      ),
      footer: Center(
        child: link('Delete Account', () async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (dialog) => AlertDialog(
              title: const Text('Delete demo account?'),
              content: const Text(
                'This clears the changes made in this demo session.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialog, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialog, true),
                  child: const Text('Delete'),
                ),
              ],
            ),
          );
          if (confirmed != true || !context.mounted) return;
          final initial = DatingState();
          state.change(() {
            state.profile
              ..clear()
              ..addAll(initial.profile);
            state.photoSlots.setAll(0, initial.photoSlots);
            state.passions
              ..clear()
              ..addAll(initial.passions);
            state.messages.clear();
            state.chatPartners.clear();
            state.editedFields.clear();
            state.likes.clear();
            state.passed.clear();
            state.requests.clear();
            state.unreadCleared.clear();
            state.selected = kyara;
            state.discoverIndex = 0;
            state.profilePhotoIndex = 0;
          });
          initial.dispose();
          context.start(Screen.welcome);
        }),
      ),
    );
  }
}

class PushPage extends StatelessWidget {
  const PushPage({super.key});

  static const descriptions = [
    'People who sent you a new message',
    'Get updates about new matches',
    'Know about people who like you',
    'Know about people who visit your profile',
    'Know when you receive gifts',
    'Receive notification of In-app',
    'Get profile tips and updates',
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.dating;
    return PageScaffold(
      title: 'Push Notifications',
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          for (final (index, entry) in state.push.entries.indexed)
            _SettingRow(
              entry.key,
              detail: descriptions[index],
              checked: entry.value,
              onChanged: (value) =>
                  state.change(() => state.push[entry.key] = value),
            ),
        ],
      ),
    );
  }
}

class ProLogo extends StatelessWidget {
  const ProLogo({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: compact ? 29 : 40,
      height: compact ? 29 : 40,
      padding: const EdgeInsets.all(5),
      decoration: const BoxDecoration(
        gradient: actionGradient,
        shape: BoxShape.circle,
      ),
      child: media('logo.png'),
    );
    const title = Text(
      'Dating Pro',
      style: TextStyle(
        color: inkRed,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        fontFamily: 'Roboto',
      ),
    );
    return compact
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [mark, const SizedBox(width: 8), title],
              ),
              Text(
                'Unlimited likes and more',
                style: TextStyle(fontSize: 9, color: context.muted),
              ),
            ],
          )
        : Column(children: [mark, const SizedBox(height: 8), title]);
  }
}

class ProPage extends StatelessWidget {
  const ProPage({super.key});
  static const plans = [
    ('1 Week', r'$4.99/week', ''),
    ('1 Month', r'$17.99/month', r'$4.49/week'),
    ('1 Year', r'$199.99/year', r'$16.69/month'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.dating;
    return PageScaffold(
      title: 'In-app',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        children: [
          const ProLogo(),
          const SizedBox(height: 15),
          for (final benefit in [
            'Unlimited likes and more',
            'Turn off adverts',
            'Swipe around the world',
          ])
            Padding(
              padding: const EdgeInsets.only(left: 10, bottom: 5),
              child: Text(
                '★     $benefit',
                style: TextStyle(fontSize: 11, color: context.muted),
              ),
            ),
          const SizedBox(height: 16),
          for (final (index, (label, price, secondary)) in plans.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: Material(
                color: context.field,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => state.change(() => state.plan = index),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: state.plan == index
                            ? inkRed
                            : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      children: [
                        if (index == 1)
                          const Text(
                            'POPULAR',
                            style: TextStyle(
                              color: inkRed,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        Row(
                          children: [
                            Checkbox(
                              value: state.plan == index,
                              onChanged: (_) =>
                                  state.change(() => state.plan = index),
                            ),
                            Expanded(
                              child: Text(
                                label,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    price,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  if (secondary.isNotEmpty)
                                    Text(
                                      secondary,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: context.muted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (index == 1)
                          Container(
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              gradient: actionGradient,
                              borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(10),
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: const Text(
                              '40% OFF Now',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const Center(
            child: Text(
              'No commitment. Cancel anytime.',
              style: TextStyle(color: inkRed, fontSize: 11),
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: ActionButton(
              'Continue',
              () => showInformation(
                context,
                'Dating Pro',
                'You selected the ${plans[state.plan].$1} plan. This is a demo subscription.',
              ),
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'Subscription automatically renews unless auto-renew is turned off at least 24 hours before current period ends. Payment is charged to your google account. Manage subscriptions and turn off auto-renewal in play store Settings.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: context.muted),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (final label in [
                'Restore',
                'Terms and Conditions',
                'Privacy Policy',
              ])
                TextButton(
                  onPressed: () => showInformation(context, label),
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 9,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
