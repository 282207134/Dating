import 'package:flutter/material.dart';

enum Screen {
  splash,
  welcome,
  login,
  forgot,
  reset,
  signUp,
  otp,
  makeProfile,
  fillProfile,
  passions,
  location,
  photos,
  profile,
  editProfile,
  discover,
  discoverDetail,
  match,
  community,
  notifications,
  filter,
  settings,
  basicInfo,
  pushNotifications,
  chats,
  conversation,
  chatPhotos,
  audioIncoming,
  audioActive,
  videoIncoming,
  videoActive,
  pro,
}

const man = 'man.jpg';
const woman = '8e608f4f.jpg';
const avatar = 'cbe79837.png';
const ricky = '1aadcff2.png';

class Person {
  const Person(this.name, this.photo, [this.age = 0, this.online = false]);

  final String name;
  final String photo;
  final int age;
  final bool online;

  String get withAge => age == 0 ? name : '$name, $age';
}

const kyara = Person('Kyara Moana', woman, 21, true);
const rickyPerson = Person('Ricky Basu', ricky, 24, true);
const people = [
  Person('Erica', 'b9def092.png', 24, true),
  Person('Anima', '10206c56.png', 19),
  Person('Kyara', woman, 21),
  Person('Nayra', 'd935385b.png', 23),
  Person('Dreamiz', '7d6cb73e.png', 18),
  Person('Alisia', '3a6603a2.png', 27, true),
  Person('Maryline', '37c10090.png', 25),
  Person('Liz', 'a491e510.png', 26, true),
  Person('Chisom', 'd51a2f1b.png', 24, true),
  Person('Kia', '32d3fa5d.png', 21, true),
  Person('Morren', 'ab7ce70f.png', 28),
  Person('Kristine', '937ed5fb.png', 22),
  Person('Viaana', '62bf7c78.png', 24),
  Person('Jules', 'a5842550.png', 26),
  rickyPerson,
];

const interests = [
  'Festivals',
  'Travel',
  'Plant-based',
  'Movies',
  'Road Trips',
  'Writer',
  'Fashion',
  'Art',
  'Stand up Comedy',
  'Coffee',
  'Cycling',
  'DIY',
  'Dog lover',
  'House Parties',
  'Swimming',
  'Outdoors',
  'Astrology',
  'Board Games',
  'Trivia',
  'Tea',
  'Yoga',
  'Environmentalism',
  'Blogging',
  'Vegan',
  'Photography',
  'Ludo',
  'Athlete',
  'Bollywood',
  'Hollywood',
  'Cricket',
  'Running',
  'Music',
  'Baking',
  'Spirituality',
  'Grab a drink',
  'Foodie',
];
const kyaraInterests = [
  'Music',
  'Travel',
  'Photography',
  'Fashion',
  'House Parties',
];
const samplePhotos = [
  'd7e4d193.png',
  '02818741.png',
  '0c7ff5d5.png',
  'f714599e.png',
];

class DatingState extends ChangeNotifier {
  ThemeMode theme = ThemeMode.light;
  Person selected = kyara;
  int discoverIndex = 0;
  int profilePhotoIndex = 0;
  final likes = <String>{};
  final passed = <String>{};
  final requests = <String>{};
  final messages = <String, List<String>>{};
  final chatPartners = <String, Person>{};
  final unreadCleared = <String>{};
  final passions = {'Music', 'Travel', 'Fashion'};
  final editedFields = <String>{};
  final photoSlots = <String?>[
    avatar,
    avatar,
    null,
    null,
    null,
    null,
    null,
    null,
    null,
  ];
  final profile = <String, String>{
    'Name': 'Jhon Martin',
    'Date of Birth': '03 March 1995',
    'Phone': '+1 920 043 4399',
    'Gender': 'Male',
    'Age': '26',
    'Sexuality': 'Straight',
    'My Interests': 'Women',
    'My university': 'University of California',
    'Location': 'Miami Beach, Florida',
    'Email': 'jhondatemartin@gmail.com',
  };
  final push = <String, bool>{
    'Messages': true,
    'New Matches': true,
    'Message likes': true,
    'Profile visitors': true,
    'Gifts': true,
    'In-app notification': false,
    'Tips': false,
  };
  bool filterApplied = false;
  bool emailNotifications = true;
  bool locationAllowed = false;
  String interestedIn = 'Women';
  String filterBy = 'All';
  String filterLocation = 'Miami Beach, Florida';
  double distance = 20;
  RangeValues ages = const RangeValues(18, 24);
  int plan = 1;

  Person get discoverPerson {
    const deck = [kyara, ...people];
    return deck[discoverIndex % deck.length];
  }

  void change(VoidCallback action) {
    action();
    notifyListeners();
  }

  void select(Person person) => change(() => selected = person);

  void swipe({required bool like}) {
    change(() {
      final person = discoverPerson;
      (like ? likes : passed).add(person.name);
      selected = person;
      discoverIndex++;
    });
  }

  void send(String message) => change(() {
    chatPartners[selected.name] = selected;
    messages.putIfAbsent(selected.name, () => []).add(message);
  });
}

class DatingScope extends InheritedNotifier<DatingState> {
  const DatingScope({
    super.key,
    required DatingState state,
    required super.child,
  }) : super(notifier: state);

  static DatingState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DatingScope>()!.notifier!;
}

extension DatingNavigation on BuildContext {
  DatingState get dating => DatingScope.of(this);

  Future<T?> open<T>(Screen screen) =>
      Navigator.of(this).pushNamed<T>(screen.name);

  void start(Screen screen) =>
      Navigator.of(this).pushNamedAndRemoveUntil(screen.name, (route) => false);

  void back([Screen fallback = Screen.discover]) {
    final nav = Navigator.of(this);
    if (nav.canPop()) {
      nav.pop();
    } else {
      start(fallback);
    }
  }
}
