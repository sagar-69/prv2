import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

part 'campus_features.dart';
part 'campus_detail.dart';
part 'campus_shell.dart';
part 'campus_rides.dart';

void main() => runApp(const UniVersePreview());

const _green = Color(0xff047857);
const _forest = Color(0xff102a23);
const _mint = Color(0xffd1fae5);
const _line = Color(0xffdce8e3);
const _canvas = Color(0xfff8fafc);
const _muted = Color(0xff48645a);
const _gold = Color(0xfffff2d1);

enum SeatStatus { available, pending, confirmed, declined }

class DemoSession extends ChangeNotifier {
  SeatStatus status = SeatStatus.available;
  final List<String> messages = [];
  final postedRides = <_PostedRide>[];
  void notifyRideChanges() => notifyListeners();
  int get seatsLeft => status == SeatStatus.confirmed ? 1 : 2;
  String get openSeatLabel => seatsLeft == 1 ? '1 seat open' : '2 seats open';

  void request() {
    if (status == SeatStatus.available || status == SeatStatus.declined) {
      status = SeatStatus.pending;
      notifyListeners();
    }
  }

  void approve() {
    if (status != SeatStatus.pending) return;
    status = SeatStatus.confirmed;
    notifyListeners();
  }

  void decline() {
    if (status != SeatStatus.pending) return;
    status = SeatStatus.declined;
    notifyListeners();
  }

  void withdraw() {
    if (status != SeatStatus.pending) return;
    status = SeatStatus.available;
    notifyListeners();
  }

  void send(String message) {
    final text = message.trim();
    if (status != SeatStatus.confirmed || text.isEmpty) return;
    messages.add(text);
    notifyListeners();
  }

  void reset() {
    status = SeatStatus.available;
    messages.clear();
    postedRides.clear();
    notifyListeners();
  }
}

class UniVersePreview extends StatefulWidget {
  const UniVersePreview({super.key});

  @override
  State<UniVersePreview> createState() => _UniVersePreviewState();
}

class _UniVersePreviewState extends State<UniVersePreview> {
  final _session = DemoSession();
  final _data = _CampusData();

  @override
  void dispose() {
    _session.dispose();
    _data.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'UniVerse UI Preview',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: _green).copyWith(
        primary: _green,
        onPrimary: Colors.white,
        primaryContainer: _mint,
        onPrimaryContainer: _forest,
      ),
      scaffoldBackgroundColor: _canvas,
      useMaterial3: true,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
      ),
    ),
    home: const _LoginPage(),
    routes: {
      '/campus': (_) => _CampusShell(session: _session, data: _data),
      '/cab-pool': (_) => _CabPoolPage(session: _session),
      '/cab-pool/ride': (_) => _RidePage(session: _session),
      '/cab-pool/organizer': (_) => _OrganizerPage(session: _session),
      '/cab-pool/chat': (_) => _RideChatPage(session: _session),
    },
  );
}

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), backgroundColor: _canvas),
    body: _Content(children: children),
  );
}

class _Content extends StatelessWidget {
  const _Content({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
          children: [
            for (var index = 0; index < children.length; index++) ...[
              if (index > 0) const SizedBox(height: 14),
              children[index],
            ],
          ],
        ),
      ),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.color = Colors.white});

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: _line),
    ),
    clipBehavior: Clip.antiAlias,
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
}

class _Banner extends StatelessWidget {
  const _Banner({required this.title, required this.body, required this.icon});

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) => _Card(
    color: _mint,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: Colors.white,
          foregroundColor: _green,
          child: Icon(icon),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'UNIVERSE  ·  UI PREVIEW',
                style: TextStyle(
                  fontSize: 11,
                  color: _green,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: _forest,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(body, style: const TextStyle(color: _muted)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _LoginPage extends StatefulWidget {
  const _LoginPage();

  @override
  State<_LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<_LoginPage> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  String? _sentTo;
  String? _error;
  bool _resent = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  void _send() {
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = 'Enter a complete email address.');
      return;
    }
    setState(() {
      _sentTo = email;
      _error = null;
      _resent = false;
    });
  }

  void _verify() {
    if (_code.text.trim() != '123456') {
      setState(() => _error = 'Use 123456 for this preview.');
      return;
    }
    Navigator.of(context).pushReplacementNamed('/campus');
  }

  @override
  Widget build(BuildContext context) => _Page(
    title: 'UniVerse',
    children: [
      const _Banner(
        title: 'Welcome to campus',
        body:
            'This is a standalone preview. No email is sent and no account is created.',
        icon: Icons.school_outlined,
      ),
      Text(
        _sentTo == null ? 'Sign in' : 'Enter your code',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      if (_sentTo == null) ...[
        const Text(
          'Try a sample campus email, such as student@campus.example.',
        ),
        TextField(
          key: const ValueKey('demo-email'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: 'Campus email',
            errorText: _error,
          ),
          onSubmitted: (_) => _send(),
        ),
        FilledButton(onPressed: _send, child: const Text('Send demo code')),
      ] else ...[
        Text('Preview sign-in for ${_sentTo!}. Demo code: 123456.'),
        TextField(
          key: const ValueKey('demo-code'),
          controller: _code,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'One-time code',
            errorText: _error,
          ),
          onSubmitted: (_) => _verify(),
        ),
        FilledButton(onPressed: _verify, child: const Text('Verify code')),
        OutlinedButton(
          onPressed: () => setState(() {
            _code.clear();
            _error = null;
            _resent = true;
          }),
          child: const Text('Resend demo code'),
        ),
        if (_resent)
          Semantics(
            liveRegion: true,
            child: const Text('Demo code refreshed. Use 123456.'),
          ),
        TextButton(
          onPressed: () => setState(() {
            _code.clear();
            _sentTo = null;
            _error = null;
          }),
          child: const Text('Change email'),
        ),
      ],
    ],
  );
}

class _CabPoolPage extends StatefulWidget {
  const _CabPoolPage({required this.session});
  final DemoSession session;

  @override
  State<_CabPoolPage> createState() => _CabPoolPageState();
}

class _CabPoolPageState extends State<_CabPoolPage> {
  DemoSession get session => widget.session;
  String query = '';
  bool get showAirport =>
      'iiitg guwahati airport'.contains(query.trim().toLowerCase());

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) => _Page(
      title: 'Cab Pool',
      children: [
        const _Banner(
          title: 'Share a cab',
          body: 'Campus ride board · Example trip',
          icon: Icons.directions_car_outlined,
        ),
        TextField(
          onChanged: (value) => setState(() => query = value),
          decoration: const InputDecoration(
            labelText: 'Search destination',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        if (showAirport)
          _Card(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('IIITG → Guwahati Airport'),
              subtitle: Text(
                'Example departure: Friday, 5:30 AM\n${session.openSeatLabel}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).pushNamed('/cab-pool/ride'),
            ),
          ),
        for (final ride in session.postedRides)
          if (!ride.canceled &&
              ride.route.toLowerCase().contains(query.trim().toLowerCase()))
            _PostedRideCard(ride, session),
        if (!showAirport &&
            !session.postedRides.any(
              (ride) =>
                  !ride.canceled &&
                  ride.route.toLowerCase().contains(query.trim().toLowerCase()),
            ))
          const _Card(child: Text('No rides match this destination.')),
        FilledButton(
          onPressed: () => _open(context, _RideForm(session)),
          child: const Text('Organize a shared cab'),
        ),
        OutlinedButton(
          onPressed: () => _open(context, _MyRides(session)),
          child: const Text('My Rides'),
        ),
        OutlinedButton(
          onPressed: () =>
              Navigator.of(context).pushNamed('/cab-pool/organizer'),
          child: const Text('Organizer view (demo)'),
        ),
      ],
    ),
  );
}

class _RidePage extends StatelessWidget {
  const _RidePage({required this.session});
  final DemoSession session;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final canRequest =
          session.status == SeatStatus.available ||
          session.status == SeatStatus.declined;
      final status = switch (session.status) {
        SeatStatus.available => 'Request a seat to join this campus ride.',
        SeatStatus.pending => 'Request sent · Seat not reserved',
        SeatStatus.confirmed => 'Seat confirmed',
        SeatStatus.declined => 'Request declined',
      };
      return _Page(
        title: 'Ride details',
        children: [
          const _Banner(
            title: 'IIITG → Guwahati Airport',
            body: 'Example departure: Friday, 5:30 AM',
            icon: Icons.route_outlined,
          ),
          _Card(
            color: session.status == SeatStatus.pending ? _gold : _mint,
            child: Semantics(liveRegion: true, child: Text(status)),
          ),
          Text(session.openSeatLabel),
          if (canRequest)
            FilledButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Request one seat?'),
                    content: const Text(
                      'The organizer must approve. Your request does not hold a seat.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Back'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Send request'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true && context.mounted) session.request();
              },
              child: const Text('Request a seat'),
            ),
          if (session.status == SeatStatus.pending) ...[
            OutlinedButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed('/cab-pool/organizer'),
              child: const Text('Organizer view (demo)'),
            ),
            TextButton(
              onPressed: session.withdraw,
              child: const Text('Withdraw request'),
            ),
          ],
          if (session.status == SeatStatus.confirmed) ...[
            const _Card(
              child: Text('Pickup: campus main gate visitor waiting area.'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed('/cab-pool/chat'),
              child: const Text('Open ride chat'),
            ),
          ],
          const Text(
            'UniVerse does not collect payments.',
            style: TextStyle(color: _muted),
          ),
        ],
      );
    },
  );
}

class _OrganizerPage extends StatelessWidget {
  const _OrganizerPage({required this.session});
  final DemoSession session;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) => _Page(
      title: 'Seat requests',
      children: [
        const _Banner(
          title: 'Organizer view',
          body:
              'You are switching roles inside the demo, not changing any account permissions.',
          icon: Icons.person_outline,
        ),
        if (session.status == SeatStatus.pending) ...[
          const _Card(child: Text('Preview student · 1 requested seat')),
          FilledButton(
            onPressed: session.approve,
            child: const Text('Approve 1 seat'),
          ),
          OutlinedButton(
            onPressed: session.decline,
            child: const Text('Decline request'),
          ),
        ] else
          _Card(
            child: Text(
              session.status == SeatStatus.confirmed
                  ? '1 confirmed rider'
                  : 'No pending requests',
            ),
          ),
        Text(session.openSeatLabel),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Back to ride'),
        ),
      ],
    ),
  );
}

class _RideChatPage extends StatefulWidget {
  const _RideChatPage({required this.session});
  final DemoSession session;

  @override
  State<_RideChatPage> createState() => _RideChatPageState();
}

class _RideChatPageState extends State<_RideChatPage> {
  final _message = TextEditingController();

  void _send() {
    widget.session.send(_message.text);
    _message.clear();
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.session,
    builder: (context, _) => _Page(
      title: 'Ride chat',
      children: [
        if (widget.session.status != SeatStatus.confirmed)
          const _Card(
            child: Text(
              'Ride chat is available only after organizer approval.',
            ),
          )
        else ...[
          const _Banner(
            title: 'Confirmed riders',
            body: 'Local demo only. Messages are not sent to anyone.',
            icon: Icons.chat_outlined,
          ),
          const _Card(
            child: Text(
              'Organizer: Meet at the main gate visitor waiting area.',
            ),
          ),
          for (final message in widget.session.messages)
            _Card(color: _mint, child: Text(message)),
          TextField(
            key: const ValueKey('ride-message'),
            controller: _message,
            decoration: const InputDecoration(
              labelText: 'Message the ride group',
            ),
            onSubmitted: (_) => _send(),
          ),
          FilledButton(onPressed: _send, child: const Text('Send in demo')),
        ],
      ],
    ),
  );
}
