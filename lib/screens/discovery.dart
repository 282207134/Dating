import 'package:flutter/material.dart';

import '../core/state.dart';
import '../core/ui.dart';

const _tags = ['Music', 'Travel', 'Photography', 'Fashion', 'House Parties'];
const _description = 'Fashion designer Texas University\nMiami Beach, Florida';

class DiscoveryPage extends StatelessWidget {
  const DiscoveryPage({super.key, this.profile = false});
  final bool profile;

  @override
  Widget build(BuildContext context) {
    final state = context.dating;
    final person = state.discoverPerson;
    final owner = state.profile['Name'];
    final ownerAge = state.editedFields.contains('Age')
        ? state.profile['Age']
        : '23';
    final photos = state.photoSlots.whereType<String>().toList();
    final photoIndex = photos.isEmpty
        ? 0
        : state.profilePhotoIndex % photos.length;
    final ownerPhoto = photos.isEmpty || photos[photoIndex] == avatar
        ? man
        : photos[photoIndex];
    void swipe(bool like) {
      state.swipe(like: like);
      if (like) context.open(Screen.match);
    }

    return Scaffold(
      body: GestureDetector(
        onTap: profile && photos.length > 1
            ? () => state.change(() => state.profilePhotoIndex++)
            : null,
        onHorizontalDragEnd: profile
            ? null
            : (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity.abs() > 150) swipe(velocity > 0);
              },
        child: Stack(
          fit: StackFit.expand,
          children: [
            media(
              profile ? ownerPhoto : person.photo,
              alignment: const Alignment(0, -.23),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 66,
              height: 276,
              child: PhotoShade(),
            ),
            const Positioned(top: 12, left: 12, child: PhotoBack()),
            Positioned(
              top: 72,
              right: 25,
              child: PhotoDots(
                current: profile ? photoIndex % 4 : state.discoverIndex % 4,
              ),
            ),
            Positioned(
              left: 30,
              right: 113,
              bottom: 90,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    profile ? '$owner, $ownerAge' : person.withAge,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 23,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    profile
                        ? 'I am a fashion designer from\nLos Angeles. I am living in USA\nfor last 10 years.'
                        : _description,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                  if (!profile) ...[
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tag in _tags) Tag(tag, white: true),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Positioned(
              right: 30,
              bottom: 90,
              child: Column(
                spacing: 15,
                children: profile
                    ? [
                        RoundAction(
                          Icons.camera_alt,
                          () => context.open(Screen.photos),
                          color: inkRed,
                        ),
                        RoundAction(
                          Icons.edit,
                          () => context.open(Screen.editProfile),
                          color: sky,
                        ),
                        RoundAction(
                          Icons.settings,
                          () => context.open(Screen.settings),
                          color: Colors.white30,
                        ),
                      ]
                    : [
                        RoundAction(
                          Icons.favorite,
                          () => swipe(true),
                          color: inkRed,
                        ),
                        RoundAction(
                          Icons.star_rounded,
                          () => swipe(true),
                          color: sky,
                        ),
                        RoundAction(
                          Icons.cancel,
                          () => swipe(false),
                          color: aqua,
                        ),
                        RoundAction(Icons.info, () {
                          state.select(person);
                          context.open(Screen.discoverDetail);
                        }, color: Colors.white30),
                      ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: MainNav(profile ? 3 : 0, onPhoto: true),
            ),
          ],
        ),
      ),
    );
  }
}

class PhotoShade extends StatelessWidget {
  const PhotoShade({super.key});

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Color(0xdd000000)],
        ),
      ),
    ),
  );
}

class PhotoBack extends StatelessWidget {
  const PhotoBack({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: () => context.back(),
    color: Colors.white,
    tooltip: 'Back',
    icon: const Icon(Icons.arrow_back, size: 21),
  );
}

class PhotoDots extends StatelessWidget {
  const PhotoDots({super.key, this.current = 0});
  final int current;

  @override
  Widget build(BuildContext context) => Column(
    children: List.generate(
      4,
      (i) => Container(
        width: 10,
        height: 10,
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: i == current ? Colors.white : Colors.transparent,
          border: Border.all(color: Colors.white),
        ),
      ),
    ),
  );
}

class DiscoverDetailPage extends StatelessWidget {
  const DiscoverDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.dating;
    final person = state.selected;
    final name = person.name;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 549,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  bottom: 10,
                  child: media(person.photo, alignment: Alignment.topCenter),
                ),
                const Positioned(top: 12, left: 12, child: PhotoBack()),
                const Positioned(top: 72, right: 25, child: PhotoDots()),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 23,
                    decoration: BoxDecoration(
                      color: context.paper,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(22),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 30,
                  bottom: 0,
                  child: RoundAction(Icons.download_rounded, () {
                    state.change(() => state.likes.add(person.name));
                    feedback(context, 'Profile saved');
                  }, color: inkRed),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.withAge,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Roboto',
                  ),
                ),
                const SizedBox(height: 7),
                note(context, _description),
                const SizedBox(height: 18),
                const Text('About'),
                const SizedBox(height: 7),
                note(
                  context,
                  'Hello I am $name fashion designer from Texas University and i am living in Florida.',
                ),
                const SizedBox(height: 18),
                const Text('Interested'),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final tag in _tags) Tag(tag)],
                ),
                const SizedBox(height: 20),
                const Text('Location'),
                const SizedBox(height: 8),
                note(context, 'Miami Beach, Florida'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MatchPage extends StatelessWidget {
  const MatchPage({super.key});

  @override
  Widget build(BuildContext context) => PageScaffold(
    title: 'Match',
    tab: 0,
    body: ListView(
      padding: const EdgeInsets.fromLTRB(30, 88, 30, 26),
      children: [
        SizedBox(
          height: 150,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Align(
                alignment: Alignment(-.78, 0),
                child: Portrait(avatar, 150),
              ),
              Align(
                alignment: const Alignment(.78, 0),
                child: Portrait(context.dating.selected.photo, 150),
              ),
              const CircleAvatar(
                radius: 30,
                backgroundColor: inkRed,
                child: Icon(Icons.favorite, color: Colors.white, size: 30),
              ),
            ],
          ),
        ),
        const SizedBox(height: 36),
        const Text(
          'Congrats it’s a Match',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: inkRed,
            fontSize: 25,
            fontWeight: FontWeight.w700,
            fontFamily: 'Roboto',
          ),
        ),
        const SizedBox(height: 12),
        note(
          context,
          'Start conversation now to each other',
          align: TextAlign.center,
        ),
        const SizedBox(height: 48),
        ActionButton('Send Message', () => context.open(Screen.conversation)),
        const SizedBox(height: 24),
        ActionButton('Keep Swiping', () => context.back(), outline: true),
      ],
    ),
  );
}

class CommunityPage extends StatelessWidget {
  const CommunityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.dating;
    final shown = state.filterApplied
        ? people
              .asMap()
              .entries
              .where((entry) {
                final (index, person) = (entry.key, entry.value);
                final genderMatches =
                    state.interestedIn == 'Both' ||
                    state.interestedIn ==
                        (person == rickyPerson ? 'Men' : 'Women');
                return genderMatches &&
                    person.age >= state.ages.start &&
                    person.age <= state.ages.end &&
                    2 + index * 1.3 <= state.distance &&
                    (state.filterBy == 'All' ||
                        (state.filterBy == 'Online' && person.online) ||
                        (state.filterBy == 'New' && index < 5));
              })
              .map((entry) => entry.value)
              .toList()
        : people;
    return PageScaffold(
      title: 'All',
      tab: 1,
      actions: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => context.open(Screen.notifications),
          icon: const Icon(Icons.notifications, size: 20),
        ),
        IconButton(
          tooltip: 'Filter',
          onPressed: () => context.open(Screen.filter),
          icon: const Icon(Icons.tune, size: 20),
        ),
      ],
      body: shown.isEmpty
          ? const Center(child: Text('No profiles match your filters.'))
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 18,
                crossAxisSpacing: 10,
                mainAxisExtent: 121,
              ),
              itemCount: shown.length,
              itemBuilder: (context, index) {
                final person = shown[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    state.select(person);
                    context.open(Screen.discoverDetail);
                  },
                  child: Column(
                    children: [
                      Portrait(person.photo, 90),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              person.withAge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          if (person.online)
                            const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: Icon(Icons.circle, size: 8, color: aqua),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class FilterPage extends StatefulWidget {
  const FilterPage({super.key});

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  late var distance = context.dating.distance;
  late var ages = context.dating.ages;
  late var interested = context.dating.interestedIn;
  late var filter = context.dating.filterBy;
  late var location = context.dating.filterLocation;

  @override
  Widget build(BuildContext context) {
    final km = distance.round();
    final from = ages.start.round();
    final to = ages.end.round();
    return PageScaffold(
      title: 'Filter',
      back: false,
      actions: [
        IconButton(
          onPressed: () => context.back(Screen.community),
          tooltip: 'Close',
          icon: const Icon(Icons.close, size: 20),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(30, 10, 30, 24),
        children: [
          const Text('Location'),
          const SizedBox(height: 12),
          PillField(
            'Location',
            initialValue: location,
            onChanged: (value) => location = value,
          ),
          const SizedBox(height: 30),
          _FilterTitle('Distance', '$km km'),
          Slider(
            value: distance,
            min: 2,
            max: 52,
            onChanged: (value) => setState(() => distance = value),
          ),
          const SizedBox(height: 11),
          const Text('Interested in'),
          const SizedBox(height: 12),
          _Options(
            const ['Men', 'Women', 'Both'],
            interested,
            (value) => setState(() => interested = value),
          ),
          const SizedBox(height: 26),
          const Text('Filter by'),
          const SizedBox(height: 12),
          _Options(
            const ['All', 'Online', 'New'],
            filter,
            (value) => setState(() => filter = value),
          ),
          const SizedBox(height: 26),
          _FilterTitle('Age range', '$from - $to'),
          RangeSlider(
            values: ages,
            min: 18,
            max: 61,
            divisions: 43,
            onChanged: (value) => setState(() => ages = value),
          ),
        ],
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(30, 12, 30, 40),
        child: ActionButton('Apply', () {
          final state = context.dating;
          state.change(() {
            state.distance = distance;
            state.ages = ages;
            state.interestedIn = interested;
            state.filterBy = filter;
            state.filterApplied = true;
            state.filterLocation = location;
          });
          context.back(Screen.community);
        }),
      ),
    );
  }
}

class _FilterTitle extends StatelessWidget {
  const _FilterTitle(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label),
      Text(value, style: const TextStyle(fontSize: 12)),
    ],
  );
}

class _Options extends StatelessWidget {
  const _Options(this.options, this.selected, this.onSelect);
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final option in options)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              showCheckmark: false,
              label: SizedBox(
                width: double.infinity,
                child: Text(option, textAlign: TextAlign.center),
              ),
              labelStyle: TextStyle(
                fontSize: 12,
                color: selected == option ? inkRed : context.muted,
              ),
              shape: const StadiumBorder(),
              backgroundColor: context.field,
              selectedColor: context.paper,
              side: BorderSide(
                color: selected == option ? inkRed : Colors.transparent,
              ),
              selected: selected == option,
              onSelected: (_) => onSelect(option),
            ),
          ),
        ),
    ],
  );
}
