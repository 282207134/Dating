import 'dart:async';

import 'package:flutter/material.dart';

import '../core/state.dart';
import '../core/ui.dart';
import 'discovery.dart';
import 'settings.dart';

const _conversations = [
  (rickyPerson, 'Thanks for request, take care…', 2),
  (Person('Alisia Marcus', '3a6603a2.png'), 'it’s nice meeting you.', 1),
  (kyara, 'Hello how are you today?', 0),
  (Person('Kia Jain', '32d3fa5d.png'), 'What are you doing thid weekend?', 2),
  (Person('Nayra Jolly', 'd935385b.png'), 'Hi how are you?', 0),
  (
    Person('Kristine Moana', '937ed5fb.png'),
    'Can you send your contact no?',
    0,
  ),
  (
    Person('Dreamiz Pary', '7d6cb73e.png'),
    'I am going to new york next month.',
    0,
  ),
  (Person('Viaana Louis', '62bf7c78.png'), 'Take care yourself.', 0),
  (Person('Viaana Louis', 'ab7ce70f.png'), 'Take care yourself.', 0),
];

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  bool searching = false;
  String query = '';

  @override
  Widget build(BuildContext context) {
    final state = context.dating;
    final seeded = _conversations.map((entry) => entry.$1.name).toSet();
    final conversations = [
      ..._conversations,
      for (final partner in state.chatPartners.values)
        if (!seeded.contains(partner.name)) (partner, 'New match', 0),
    ];
    return PageScaffold(
      title: 'Chat',
      tab: 2,
      actions: [
        IconButton(
          tooltip: searching ? 'Close search' : 'Search',
          onPressed: () => setState(() {
            searching = !searching;
            query = '';
          }),
          icon: Icon(searching ? Icons.close : Icons.search, size: 20),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          if (searching)
            PillField(
              'Search conversations',
              onChanged: (value) =>
                  setState(() => query = value.trim().toLowerCase()),
            ),
          for (final (person, message, unread) in conversations)
            if (person.name.toLowerCase().contains(query))
              PersonRow(
                person,
                state.messages[person.name]?.lastOrNull ?? message,
                trailing:
                    unread == 0 || state.unreadCleared.contains(person.name)
                    ? null
                    : CircleAvatar(
                        backgroundColor: inkRed,
                        radius: 9,
                        child: Text(
                          '$unread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                onTap: () {
                  state.change(() {
                    state.selected = person;
                    state.unreadCleared.add(person.name);
                  });
                  context.open(
                    person == rickyPerson
                        ? Screen.chatPhotos
                        : Screen.conversation,
                  );
                },
              ),
        ],
      ),
    );
  }
}

const _chat = [
  (false, 'Hello', '10:50 PM'),
  (false, 'We will meet as soon as\npossible..', '10:50 PM'),
  (false, 'ok?', '10:50 PM'),
  (true, 'Ok np', '10:52 PM'),
  (true, 'its my plazzer', '10:52 PM'),
  (false, 'are you sleeping right now?', '10:52 PM'),
  (true, 'not anymore..', '10:53 PM'),
  (true, 'what happen?', '10:53 PM'),
  (false, 'Sorry.. I know it’s late but i tell you\nabout trip', '10:54 PM'),
  (true, 'tell what?', '10:54 PM'),
  (false, 'are you come with me?', '10:54 PM'),
  (true, 'yes', '10:55 PM'),
  (false, 'ok', '10:55 PM'),
  (true, 'good night', '10:55 PM'),
];

class ConversationPage extends StatefulWidget {
  const ConversationPage({super.key, this.attachments = false});
  final bool attachments;

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final input = TextEditingController();
  final scroll = ScrollController();
  late bool keyboard = widget.attachments;

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    context.dating.send(text);
    input.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) {
        scroll.animateTo(
          scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void type(String key) {
    final text = input.text;
    input.text = key == '⌫'
        ? (text.isEmpty ? '' : text.substring(0, text.length - 1))
        : text + key;
    input.selection = TextSelection.collapsed(offset: input.text.length);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.dating;
    final person = state.selected;
    return PageScaffold(
      header: SizedBox(
        height: 72,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              IconButton(
                onPressed: () => context.back(Screen.chats),
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back, size: 21),
              ),
              const SizedBox(width: 14),
              Portrait(person.photo, 34),
              const SizedBox(width: 12),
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
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (widget.attachments)
                      Text(
                        'Online',
                        style: TextStyle(color: context.muted, fontSize: 10),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Video call',
                onPressed: () => context.open(Screen.videoIncoming),
                icon: const Icon(Icons.video_call, size: 21),
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                tooltip: 'Audio call',
                onPressed: () => context.open(Screen.audioIncoming),
                icon: const Icon(Icons.call, size: 19),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        controller: scroll,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        children: [
          if (widget.attachments) ...[
            const _Bubble(false, 'Hi', '10:50 PM'),
            const _Bubble(false, 'Send me a pic', '10:50 PM'),
            const _Bubble(true, 'Ok np', '10:52 PM'),
            const Align(
              alignment: Alignment.centerRight,
              child: _PhotoMessage(),
            ),
            const _Bubble(false, 'Ohh, It’s really nice pic', '10:54 PM'),
            const _Bubble(true, 'thanks', '10:54 PM'),
            const _Bubble(false, 'Welcome', '10:54 PM'),
          ] else if (person == kyara)
            for (final (sent, text, time) in _chat) _Bubble(sent, text, time),
          for (final text in state.messages[person.name] ?? const <String>[])
            _Bubble(true, text, 'Now'),
        ],
      ),
      footer: Column(
        children: [
          ColoredBox(
            color: context.paper,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                8,
                widget.attachments ? 3 : 12,
                7,
                widget.attachments ? 3 : 12,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Photo conversation',
                    onPressed: () => widget.attachments
                        ? showGallery(context)
                        : context.open(Screen.chatPhotos),
                    icon: const Icon(Icons.sentiment_satisfied_alt, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                  Expanded(
                    child: TextField(
                      controller: input,
                      readOnly: widget.attachments,
                      onTap: widget.attachments
                          ? () => setState(() => keyboard = true)
                          : null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => send(),
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Type a message here…',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 7,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: send,
                    tooltip: 'Send',
                    icon: const Icon(
                      Icons.send_rounded,
                      color: inkRed,
                      size: 21,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
          ),
          if (widget.attachments && keyboard)
            _ChatKeyboard(
              type: type,
              close: () => setState(() => keyboard = false),
              send: send,
            ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.sent, this.text, this.time);
  final bool sent;
  final String text;
  final String time;

  @override
  Widget build(BuildContext context) => Align(
    alignment: sent ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 265),
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(12, 7, 10, 6),
      decoration: BoxDecoration(
        color: context.panel,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(7),
          topRight: const Radius.circular(7),
          bottomLeft: Radius.circular(sent ? 7 : 0),
          bottomRight: Radius.circular(sent ? 0 : 7),
        ),
      ),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(fontSize: 13),
          children: [
            TextSpan(text: text),
            TextSpan(
              text: '   $time',
              style: TextStyle(fontSize: 8, color: context.muted),
            ),
            if (sent)
              const TextSpan(
                text: '  R',
                style: TextStyle(fontSize: 8, color: inkRed),
              ),
          ],
        ),
      ),
    ),
  );
}

class _PhotoMessage extends StatelessWidget {
  const _PhotoMessage();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 174,
    height: 181,
    child: GridView.count(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 7),
      crossAxisCount: 2,
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      children: [
        for (final (i, photo) in samplePhotos.indexed)
          GestureDetector(
            onTap: () => showGallery(context, initial: i),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  media(photo),
                  if (i == samplePhotos.length - 1)
                    const ColoredBox(
                      color: Colors.black38,
                      child: Center(
                        child: Text(
                          '+2',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

Future<void> showGallery(BuildContext context, {int initial = 0}) async {
  final controller = PageController(initialPage: initial);
  await showDialog<void>(
    context: context,
    builder: (dialog) => Dialog(
      child: SizedBox(
        height: 310,
        child: PageView(
          controller: controller,
          children: [
            for (final photo in samplePhotos) media(photo, fit: BoxFit.contain),
          ],
        ),
      ),
    ),
  );
  controller.dispose();
}

class _ChatKeyboard extends StatelessWidget {
  const _ChatKeyboard({
    required this.type,
    required this.close,
    required this.send,
  });
  final ValueChanged<String> type;
  final VoidCallback close;
  final VoidCallback send;

  @override
  Widget build(BuildContext context) {
    Widget keys(List<String> values) => Expanded(
      child: Row(
        children: [
          for (final key in values)
            Expanded(
              child: InkWell(
                onTap: () => type(key),
                child: Center(
                  child: Text(key, style: const TextStyle(fontSize: 16)),
                ),
              ),
            ),
        ],
      ),
    );
    return Container(
      height: 216,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      color: context.field,
      child: Column(
        children: [
          keys('1234567890'.split('')),
          keys('QWERTYUIOP'.split('')),
          keys('ASDFGHJKL'.split('')),
          keys([...('ZXCVBNM'.split('')), '⌫']),
          Expanded(
            child: Row(
              children: [
                IconButton(
                  onPressed: close,
                  icon: const Icon(Icons.keyboard_hide_outlined, size: 20),
                  tooltip: 'Hide keyboard',
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => type(' '),
                    child: Container(
                      height: 23,
                      color: context.divider,
                      alignment: Alignment.center,
                      child: const Text(
                        'space',
                        style: TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: send,
                  icon: const Icon(Icons.keyboard_return, color: inkRed),
                  tooltip: 'Send message',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CallPage extends StatefulWidget {
  const CallPage({super.key, required this.video, required this.active});
  final bool video;
  final bool active;

  @override
  State<CallPage> createState() => _CallPageState();
}

class _CallPageState extends State<CallPage> {
  bool mute = false;
  bool loud = false;
  int seconds = 192;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    if (widget.active && !widget.video) {
      timer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => setState(() => seconds++),
      );
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final person = context.dating.selected;
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    final photo = widget.video && !widget.active ? man : person.photo;
    final bottom = widget.video ? 33.0 : 63.0;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          media(photo),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 380,
            child: PhotoShade(),
          ),
          const Positioned(top: 12, left: 12, child: PhotoBack()),
          if (!widget.video || !widget.active)
            Positioned(
              left: 24,
              right: 24,
              bottom: 206,
              child: Column(
                children: [
                  Text(
                    person.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 22,
                      fontFamily: 'Roboto',
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    widget.active
                        ? '$mins:$secs'
                        : widget.video
                        ? 'Video Call'
                        : 'Audio Call',
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),
          if (widget.video && widget.active)
            Positioned(
              right: 36,
              bottom: 146,
              width: 90,
              height: 120,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: media(man),
              ),
            ),
          Positioned(
            bottom: bottom,
            left: 30,
            right: 30,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                if (widget.active)
                  _CallAction(
                    'Mute',
                    mute ? Icons.mic_off : Icons.mic,
                    Colors.white24,
                    () => setState(() => mute = !mute),
                    active: mute,
                  ),
                _CallAction(
                  'Decline',
                  Icons.call_end,
                  inkRed,
                  () => context.back(Screen.chats),
                ),
                if (widget.active)
                  _CallAction(
                    'Volume',
                    loud ? Icons.volume_up : Icons.volume_down,
                    Colors.white24,
                    () => setState(() => loud = !loud),
                    active: loud,
                  )
                else
                  _CallAction(
                    'Accept',
                    widget.video ? Icons.videocam : Icons.call,
                    aqua,
                    () {
                      Navigator.of(context).pushReplacementNamed(
                        (widget.video ? Screen.videoActive : Screen.audioActive)
                            .name,
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CallAction extends StatelessWidget {
  const _CallAction(
    this.label,
    this.icon,
    this.color,
    this.onTap, {
    this.active = false,
  });
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      RoundAction(icon, onTap, color: color, size: 54, active: active),
      const SizedBox(height: 10),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
    ],
  );
}
