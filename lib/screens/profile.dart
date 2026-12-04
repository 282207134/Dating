import 'package:flutter/material.dart';

import '../core/state.dart';
import '../core/ui.dart';

class ProfileEditor extends StatelessWidget {
  const ProfileEditor({
    super.key,
    this.edit = false,
    this.showPassions = false,
  });
  final bool edit;
  final bool showPassions;

  @override
  Widget build(BuildContext context) {
    final state = context.dating;
    final content = PageScaffold(
      title: edit ? 'Edit Profile' : 'Profile',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(30, 18, 30, 26),
        children: [
          if (edit) ...[
            const Text('My Photos'),
            const SizedBox(height: 20),
            const PhotoGrid(count: 6),
            const SizedBox(height: 24),
            const Text('My Info'),
          ] else
            Center(
              child: Stack(
                children: [
                  Portrait(state.photoSlots.first ?? avatar, 140),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: RoundAction(
                      Icons.camera_alt_rounded,
                      () => context.open(Screen.photos),
                      color: inkRed,
                      size: 39,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 32),
          const _ProfileValue('Name', true),
          _ProfileValue('Date of Birth', true),
          _ProfileValue('Phone', edit),
          Row(
            children: [
              Expanded(child: _ProfileValue('Gender', edit)),
              const SizedBox(width: 12),
              Expanded(child: _ProfileValue('Age', edit)),
            ],
          ),
          _ProfileValue('Sexuality', edit),
          _ProfileValue('My Interests', edit),
          _ProfileValue('My university', edit),
          _ProfileValue(
            'Passions',
            edit,
            onTap: () => context.open(Screen.passions),
          ),
          _ProfileValue('Location', edit),
          const SizedBox(height: 25),
          ActionButton(
            'Continue',
            () => edit
                ? context.back(Screen.profile)
                : context.open(Screen.location),
          ),
        ],
      ),
    );
    if (!showPassions) return content;
    return Stack(
      children: [
        content,
        Positioned.fill(
          child: GestureDetector(
            onTap: () => context.back(Screen.fillProfile),
            child: const ColoredBox(color: Colors.black26),
          ),
        ),
        const Align(alignment: Alignment.bottomCenter, child: _PassionSheet()),
      ],
    );
  }
}

class _ProfileValue extends StatelessWidget {
  const _ProfileValue(this.label, this.showValue, {this.onTap});
  final String label;
  final bool showValue;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final state = context.dating;
    final value = label == 'Passions'
        ? state.passions.join(', ')
        : state.profile[label] ?? '';
    final choices = switch (label) {
      'Gender' => ['Male', 'Female', 'Non-binary'],
      'Sexuality' => ['Straight', 'Gay', 'Bisexual', 'Other'],
      'My Interests' => ['Men', 'Women', 'Both'],
      _ => <String>[],
    };

    Future<void> editValue() async {
      final newValue = await showDialog<String>(
        context: context,
        builder: (dialog) {
          var draft = value;
          return AlertDialog(
            title: Text(label),
            content: choices.isEmpty
                ? TextFormField(
                    initialValue: value,
                    autofocus: true,
                    onChanged: (text) => draft = text,
                    keyboardType: label == 'Age' || label == 'Phone'
                        ? TextInputType.phone
                        : TextInputType.text,
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final item in choices)
                        ListTile(
                          title: Text(item),
                          onTap: () => Navigator.pop(dialog, item),
                        ),
                    ],
                  ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: const Text('Cancel'),
              ),
              if (choices.isEmpty)
                TextButton(
                  onPressed: () => Navigator.pop(dialog, draft.trim()),
                  child: const Text('Save'),
                ),
            ],
          );
        },
      );
      if (newValue != null && newValue.isNotEmpty) {
        state.change(() {
          state.profile[label] = newValue;
          state.editedFields.add(label);
        });
      }
    }

    final hasValue =
        (showValue || state.editedFields.contains(label)) && value.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Material(
        color: context.field,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap ?? editValue,
          child: Container(
            height: 48,
            padding: EdgeInsets.symmetric(
              horizontal: label == 'Age' || label == 'Gender' ? 21 : 30,
            ),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasValue && {'Name', 'Date of Birth'}.contains(label))
                        Text(
                          label,
                          style: const TextStyle(color: inkRed, fontSize: 9),
                        ),
                      Text(
                        hasValue ? value : label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: hasValue ? context.ink : context.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (choices.isNotEmpty || onTap != null)
                  Icon(
                    Icons.keyboard_arrow_down,
                    size: 16,
                    color: context.muted,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PassionSheet extends StatefulWidget {
  const _PassionSheet();

  @override
  State<_PassionSheet> createState() => _PassionSheetState();
}

class _PassionSheetState extends State<_PassionSheet> {
  late final Set<String> selected = {...context.dating.passions};

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    heightFactor: .475,
    widthFactor: 1,
    child: Material(
      color: context.paper,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'Passions',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 5,
                runSpacing: 7,
                children: [
                  for (final item in interests)
                    Tag(
                      item,
                      selected: selected.contains(item),
                      onTap: () => setState(() {
                        if (!selected.remove(item)) selected.add(item);
                      }),
                    ),
                ],
              ),
            ],
          ),
          Positioned(
            right: 24,
            top: -18,
            child: RoundAction(
              Icons.check,
              () {
                context.dating.change(
                  () => context.dating.passions
                    ..clear()
                    ..addAll(selected),
                );
                context.back(Screen.fillProfile);
              },
              color: inkRed,
              size: 39,
            ),
          ),
        ],
      ),
    ),
  );
}

class LocationPage extends StatelessWidget {
  const LocationPage({super.key});

  @override
  Widget build(BuildContext context) => PageScaffold(
    title: '',
    body: ListView(
      padding: const EdgeInsets.fromLTRB(30, 94, 30, 15),
      children: [
        Center(
          child: CircleAvatar(
            backgroundColor: context.panel,
            radius: 65,
            child: Icon(Icons.location_on, size: 65, color: context.muted),
          ),
        ),
        const SizedBox(height: 48),
        Center(child: heading('Enable\nLocation')),
        const SizedBox(height: 25),
        note(
          context,
          'Please enable your location for using\nthe app smoothly',
          align: TextAlign.center,
        ),
      ],
    ),
    footer: Padding(
      padding: const EdgeInsets.fromLTRB(30, 0, 30, 8),
      child: Column(
        children: [
          ActionButton('Allow Location', () {
            context.dating.change(() => context.dating.locationAllowed = true);
            context.open(Screen.photos);
          }),
          const SizedBox(height: 8),
          link('May be later', () => context.open(Screen.photos)),
        ],
      ),
    ),
  );
}

class PhotosPage extends StatelessWidget {
  const PhotosPage({super.key});

  @override
  Widget build(BuildContext context) => PageScaffold(
    title: '',
    body: ListView(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      children: [
        Center(child: heading('Add photos')),
        const SizedBox(height: 7),
        note(context, 'Please add minimum 2 photos', align: TextAlign.center),
        const SizedBox(height: 50),
        const PhotoGrid(count: 9),
      ],
    ),
    footer: Padding(
      padding: const EdgeInsets.fromLTRB(30, 14, 30, 70),
      child: ActionButton('Save', () {
        if (context.dating.photoSlots.whereType<String>().length < 2) {
          feedback(context, 'Please add minimum 2 photos');
        } else {
          context.start(Screen.profile);
        }
      }),
    ),
  );
}

class PhotoGrid extends StatelessWidget {
  const PhotoGrid({super.key, required this.count});
  final int count;

  Future<void> _choose(BuildContext context, int index) async {
    final state = context.dating;
    final photo = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choose a demo photo'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              children: [
                for (final name in [avatar, man, woman, ricky])
                  IconButton(
                    onPressed: () => Navigator.pop(sheet, name),
                    icon: Portrait(name, 52),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    if (photo != null) state.change(() => state.photoSlots[index] = photo);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.dating;
    final panel = context.panel;
    final muted = context.muted;
    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 15,
        crossAxisSpacing: 15,
      ),
      itemBuilder: (context, i) {
        final photo = state.photoSlots[i];
        return Stack(
          children: [
            Positioned.fill(
              right: photo == null ? 0 : 4,
              bottom: photo == null ? 0 : 4,
              child: Material(
                color: panel,
                borderRadius: BorderRadius.circular(9),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _choose(context, i),
                  child: photo == null
                      ? Icon(Icons.add, color: muted, size: 24)
                      : media(photo == avatar ? 'profile-thumb.png' : photo),
                ),
              ),
            ),
            if (photo != null)
              Positioned(
                bottom: 0,
                right: 0,
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: () => state.change(() => state.photoSlots[i] = null),
                    customBorder: const CircleBorder(),
                    child: const Padding(
                      padding: EdgeInsets.all(3),
                      child: Icon(Icons.close, color: inkRed, size: 13),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
