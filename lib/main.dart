import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const AmcApp());

const appTitle = 'Ballesteros App';
const chatName = 'Bot';

class AmcApp extends StatelessWidget {
  const AmcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF3F51B5),
        scaffoldBackgroundColor: const Color(0xFFF4F2FB),
      ),
      home: const HomeScreen(),
    );
  }
}

class Msg {
  final String text;
  final bool fromUser;
  Msg(this.text, {required this.fromUser});
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _open = false;
  int _tab = 0;
  bool _typing = false;
  final _text = TextEditingController();
  final _scroll = ScrollController();
  final List<Msg> _msgs = [
    Msg('Hello! Welcome to AMC app.', fromUser: false),
    Msg('Welcome!', fromUser: false),
  ];

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send() {
    final t = _text.text.trim();
    if (t.isEmpty) return;
    setState(() {
      _msgs.add(Msg(t, fromUser: true));
    });
    _text.clear();
    _toBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: const Text(appTitle, style: TextStyle(fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Help'),
                content: const Text('Tap the chat button to talk with us.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('OK'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Text(
                  appTitle,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
              ),
              _drawerItem(0, 'Home', Icons.home_outlined, Icons.home),
              _drawerItem(1, 'Profile', Icons.person_outline, Icons.person),
              _drawerItem(
                2,
                'Settings',
                Icons.settings_outlined,
                Icons.settings,
              ),
            ],
          ),
        ),
      ),
      body: _tab != 0
          ? const SizedBox.expand()
          : LayoutBuilder(
              builder: (context, box) {
                final panelH = math.max(
                  140.0,
                  math.min(360.0, box.maxHeight - 96),
                );
                return Stack(
                  children: [
                    if (_open)
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 84,
                        child: _chatPanel(panelH),
                      ),
                  ],
                );
              },
            ),
      floatingActionButton: _tab != 0
          ? null
          : FloatingActionButton(
              onPressed: () => setState(() {
                _open = !_open;
                if (_open) _toBottom();
              }),
              child: const Icon(Icons.chat_bubble_outline),
            ),
    );
  }

  Widget _drawerItem(int i, String label, IconData icon, IconData selIcon) {
    return ListTile(
      leading: Icon(_tab == i ? selIcon : icon),
      title: Text(label),
      selected: _tab == i,
      onTap: () {
        setState(() => _tab = i);
        Navigator.pop(context);
      },
    );
  }

  Widget _chatPanel(double height) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(14),
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            // header
            Container(
              color: cs.primaryContainer,
              padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      chatName,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => setState(() => _open = false),
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.close, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            // messages
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(10),
                itemCount: _msgs.length + (_typing ? 1 : 0),
                itemBuilder: (_, i) {
                  if (i == _msgs.length) return _typingRow(cs);
                  return _row(_msgs[i], cs);
                },
              ),
            ),
            // input
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 6, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      onSubmitted: (_) => _send(),
                      textInputAction: TextInputAction.send,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  IconButton(onPressed: _send, icon: const Icon(Icons.send)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(bool user, ColorScheme cs) => CircleAvatar(
    radius: 11,
    backgroundColor: cs.primaryContainer,
    child: Icon(
      user ? Icons.person : Icons.smart_toy_outlined,
      size: 13,
      color: cs.onPrimaryContainer,
    ),
  );

  Widget _row(Msg m, ColorScheme cs) {
    final bubble = Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: m.fromUser ? cs.primary : const Color(0xFFEDEDF2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          m.text,
          style: TextStyle(
            fontSize: 12.5,
            color: m.fromUser ? cs.onPrimary : Colors.black87,
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: m.fromUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: m.fromUser
            ? [bubble, const SizedBox(width: 6), _avatar(true, cs)]
            : [_avatar(false, cs), const SizedBox(width: 6), bubble],
      ),
    );
  }

  Widget _typingRow(ColorScheme cs) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        _avatar(false, cs),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFEDEDF2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const SizedBox(
            width: 26,
            child: LinearProgressIndicator(minHeight: 3),
          ),
        ),
      ],
    ),
  );
}
