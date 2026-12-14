part of 'main.dart';

class _CampusModule {
  const _CampusModule(this.title, this.caption, this.icon, this.tint);
  final String title, caption;
  final IconData icon;
  final Color tint;
}

const _market = _CampusModule(
  'Buy & Sell',
  'Find pre-loved student gear',
  Icons.storefront_outlined,
  Color(0xffffefd9),
);
const _lost = _CampusModule(
  'Lost & Found',
  'Get campus belongings home',
  Icons.search_off_outlined,
  Color(0xffece8ff),
);
const _ann = _CampusModule(
  'Announcements',
  'Keep up with campus notices',
  Icons.campaign_outlined,
  Color(0xffe0efff),
);
const _events = _CampusModule(
  'Events',
  'Find something worth showing up for',
  Icons.event_outlined,
  Color(0xffffe8ed),
);
const _study = _CampusModule(
  'Study Resources',
  'Notes, slides and past papers',
  Icons.auto_stories_outlined,
  Color(0xffe4f4e7),
);
const _rooms = _CampusModule(
  'Anonymous Rooms',
  'Campus group chats with aliases',
  Icons.forum_outlined,
  Color(0xffe8eaff),
);
const _cab = _CampusModule(
  'Cab Pool',
  'Find a ride and request a seat',
  Icons.directions_car_outlined,
  _mint,
);
const _exploreModules = [_cab, _market, _lost, _ann, _events, _study];

void _open(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

void _feedback(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

class _Entry {
  _Entry(
    this.title,
    this.tag,
    this.meta,
    this.body,
    this.icon, {
    this.mine = false,
    this.price,
  });
  String title, tag, meta, body;
  final IconData icon;
  final bool mine;
  String? price;
  bool saved = false, closed = false, draft = false;
  String eventStatus = '';
  bool eventOffer = false;
  int likes = 0;
  bool liked = false;
  final List<String> replies = [], photos = [], claims = [], tips = [];
  final photoBytes = <String, Uint8List>{};
  bool claimAccepted = false;
}

class _Thread {
  _Thread(this.title, this.context, {this.room = false});
  final String title, context;
  final bool room;
  bool blocked = false;
  final List<String> messages = [];
}

class _CampusData extends ChangeNotifier {
  _CampusData() {
    reset();
  }
  bool admin = false;
  String name = 'Preview student', bio = 'IIIT Guwahati · Student';
  bool alertsEnabled = true;
  final threads = <_Thread>[];
  final notifications = <String, bool>{};
  final reports = <String>[];
  final entries = <_CampusModule, List<_Entry>>{};
  final feed = <_Entry>[];

  void changed() => notifyListeners();

  void notice(String text) {
    notifications[text] = false;
    changed();
  }

  _Thread thread(String title, String context, {bool room = false}) {
    for (final thread in threads) {
      if (thread.title == title &&
          thread.context == context &&
          thread.room == room)
        return thread;
    }
    final thread = _Thread(title, context, room: room);
    threads.add(thread);
    changed();
    return thread;
  }

  void reset() {
    admin = false;
    alertsEnabled = true;
    name = 'Preview student';
    bio = 'IIIT Guwahati · Student';
    threads.clear();
    reports.clear();
    notifications
      ..clear()
      ..['Campus library hours are updated'] = false;
    feed
      ..clear()
      ..addAll([
        _Entry(
          'Good evening, campus!',
          'Campus life',
          'Campus Community · Today',
          'What should we cover at the next student town hall? Drop your suggestions below.',
          Icons.groups_outlined,
        )..likes = 12,
        _Entry(
          'Library hours are updated',
          'Campus update',
          'Library Desk · Today',
          'The reading room will stay open later this week. Find the schedule in Announcements.',
          Icons.local_library_outlined,
        )..likes = 7,
      ]);
    entries
      ..clear()
      ..addAll({
        _market: [
          _Entry(
            'DSA & OS book set',
            'Books',
            'Good condition · Hostel A',
            'Two semester books with a few highlighted pages. Campus pickup only.',
            Icons.menu_book_outlined,
            price: '₹450',
          ),
          _Entry(
            'Desk lamp',
            'Hostel essentials',
            'Like new · Hostel B',
            'Compact lamp with three brightness settings.',
            Icons.light_outlined,
            price: '₹300',
            mine: true,
          ),
          _Entry(
            'Scientific calculator',
            'Electronics',
            'Good condition · Academic Block',
            'Working calculator with the original cover.',
            Icons.calculate_outlined,
            price: '₹650',
          ),
        ],
        _lost: [
          _Entry(
            'Blue umbrella',
            'Lost',
            'Academic Block · Today',
            'Left near the ground-floor noticeboard. Send a private tip if spotted.',
            Icons.umbrella_outlined,
          ),
          _Entry(
            'Wireless earbuds case',
            'Found',
            'Library entrance · Today',
            'Describe a detail only the owner would know. Please don’t post identifying details publicly.',
            Icons.headphones_outlined,
            mine: true,
          )..claims.add('The inside of the lid has a small star sticker.'),
          _Entry(
            'Silver keyring',
            'Found',
            'Student Centre · Yesterday',
            'A keyring was turned in near the student centre.',
            Icons.key_outlined,
          ),
        ],
        _ann: [
          _Entry(
            'Extended library hours',
            'Academic',
            'Library Desk · Today',
            'The reading room is open until 10 PM this week. Carry your campus ID and keep group discussions outside.',
            Icons.local_library_outlined,
          ),
          _Entry(
            'Water maintenance notice',
            'Campus services',
            'Facilities Desk · Today',
            'Fill your bottles ahead of Thursday’s maintenance window. Use the ground-floor dispenser during the work.',
            Icons.water_drop_outlined,
          ),
        ],
        _events: [
          _Entry(
            'Design Jam: Campus Edition',
            'Upcoming',
            'Friday · 5:00 PM · Seminar Hall',
            'Bring a campus problem and sketch a solution with other students. Free entry; limited seats.',
            Icons.draw_outlined,
          ),
          _Entry(
            'Intro to Robotics',
            'Full',
            'Saturday · 11:00 AM · Lab 2',
            'Build a sensor demo with the robotics club. This session is full; join the waitlist for a spot.',
            Icons.precision_manufacturing_outlined,
          ),
          _Entry(
            'Campus Open Mic',
            'Past',
            'Student Centre · Last week',
            'Highlights from an evening of music and spoken word.',
            Icons.mic_none,
          )..photos.add('Open mic stage'),
        ],
        _study: [
          _Entry(
            'Operating Systems: Process notes',
            'Notes',
            'B.Tech CSE · Semester 4 · Operating Systems',
            'Process states, scheduling and context switching. Source: demo resource library.',
            Icons.description_outlined,
          ),
          _Entry(
            'Computer Networks: Routing slides',
            'Slides',
            'B.Tech CSE · Semester 5 · Computer Networks',
            'Routing protocols, routing tables and shortest paths. Source: demo resource library.',
            Icons.slideshow_outlined,
          ),
          _Entry(
            'Operating Systems: Sample paper',
            'PYQs',
            'B.Tech CSE · Semester 4 · Operating Systems',
            'Sample revision paper. No actual exam material is included in this demo.',
            Icons.quiz_outlined,
          ),
        ],
        _rooms: [
          _Entry(
            'Campus Commons',
            'Social',
            'Campus verified · Alias: Emerald Finch',
            'A group room for everyday campus conversation. Aliases hide names from peers; authorized moderation would be separate.',
            Icons.forum_outlined,
          ),
          _Entry(
            'Exam Week Check-in',
            'Study',
            'Campus verified · Alias: Mint Sparrow',
            'Swap revision tips and ask for help. No anonymous DMs.',
            Icons.school_outlined,
          ),
        ],
      });
    changed();
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile(this.module, this.onTap);
  final _CampusModule module;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => _Card(
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: module.tint,
        foregroundColor: _forest,
        child: Icon(module.icon),
      ),
      title: Text(
        module.title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(module.caption),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

Widget _section(BuildContext context, String title) => Text(
  title,
  style: Theme.of(
    context,
  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: _forest),
);

Widget _cover(IconData icon, Color tint, {double height = 88}) => Container(
  height: height,
  width: double.infinity,
  decoration: BoxDecoration(
    gradient: LinearGradient(colors: [tint, Color.lerp(tint, _mint, .52)!]),
    borderRadius: BorderRadius.circular(13),
  ),
  alignment: Alignment.center,
  child: Icon(icon, color: _green, size: height / 2),
);

class _ModulePage extends StatefulWidget {
  const _ModulePage(this.module, this.data, {this.initialFilter = 'All'});
  final _CampusModule module;
  final _CampusData data;
  final String initialFilter;
  @override
  State<_ModulePage> createState() => _ModulePageState();
}

class _ModulePageState extends State<_ModulePage> {
  late String filter = widget.initialFilter;
  String query = '';
  final search = TextEditingController();
  final program = ValueNotifier<String>('All programs');
  final semester = ValueNotifier<String>('Any semester');
  final subject = ValueNotifier<String>('Any subject');
  @override
  void dispose() {
    search.dispose();
    program.dispose();
    semester.dispose();
    subject.dispose();
    super.dispose();
  }

  List<String> get filters => switch (widget.module) {
    _market => [
      'All',
      'Books',
      'Electronics',
      'Hostel essentials',
      'Saved',
      'My listings',
    ],
    _lost => ['All', 'Lost', 'Found', 'My reports'],
    _ann => ['All', 'Academic', 'Campus services', 'Saved'],
    _events => ['All', 'Upcoming', 'Past', 'My Events'],
    _study => ['All', 'Notes', 'Slides', 'PYQs', 'Saved'],
    _ => ['All', 'Social', 'Study'],
  };

  bool _matches(_Entry item) {
    if (!'${item.title} ${item.meta} ${item.tag}'.toLowerCase().contains(
      query.trim().toLowerCase(),
    ))
      return false;
    if (widget.module == _study) {
      if (program.value != 'All programs' && !item.meta.contains(program.value))
        return false;
      if (semester.value != 'Any semester' &&
          !item.meta.contains(semester.value))
        return false;
      if (subject.value != 'Any subject' && !item.meta.contains(subject.value))
        return false;
    }
    return switch (filter) {
      'All' => !item.closed && !item.draft,
      'Saved' => item.saved,
      'My listings' || 'My reports' => item.mine,
      'My Events' => item.eventStatus.isNotEmpty,
      'Upcoming' => item.tag == 'Upcoming' || item.tag == 'Full',
      _ => item.tag == filter && !item.closed && !item.draft,
    };
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.data,
    builder: (context, _) {
      final mod = widget.module;
      final items = widget.data.entries[mod]!.where(_matches).toList();
      final canPost =
          mod == _market ||
          mod == _lost ||
          (widget.data.admin && (mod == _events || mod == _ann));
      final action = switch (mod) {
        _market => 'Sell an item',
        _lost => 'Report an item',
        _events => 'Create event',
        _ => 'Publish notice',
      };
      return _Page(
        title: mod.title,
        children: [
          _Banner(title: mod.title, body: mod.caption, icon: mod.icon),
          if (mod == _rooms)
            const _Card(
              child: Text(
                'Group rooms only. Your room alias is visible to classmates, not your profile name. This demo stays on your device.',
              ),
            ),
          if (canPost)
            FilledButton.icon(
              onPressed: () =>
                  _open(context, _EntryForm(widget.data, module: mod)),
              icon: const Icon(Icons.add),
              label: Text(action),
            ),
          TextField(
            controller: search,
            onChanged: (v) => setState(() => query = v),
            decoration: InputDecoration(
              labelText: 'Search ${mod.title}',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () => setState(() {
                        search.clear();
                        query = '';
                      }),
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          if (mod == _study)
            Wrap(
              spacing: 8,
              children: [
                _select(program, ['All programs', 'B.Tech CSE', 'B.Tech ECE']),
                _select(semester, ['Any semester', 'Semester 4', 'Semester 5']),
                _select(subject, [
                  'Any subject',
                  'Operating Systems',
                  'Computer Networks',
                ]),
              ],
            ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final option in filters)
                ChoiceChip(
                  label: Text(option),
                  selected: option == filter,
                  onSelected: (_) => setState(() => filter = option),
                ),
            ],
          ),
          if (items.isEmpty)
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Nothing here yet'),
                  TextButton(
                    onPressed: () => setState(() {
                      query = '';
                      search.clear();
                      filter = 'All';
                      program.value = 'All programs';
                      semester.value = 'Any semester';
                      subject.value = 'Any subject';
                    }),
                    child: const Text('Clear filters'),
                  ),
                ],
              ),
            ),
          if (mod == _market && items.isNotEmpty)
            LayoutBuilder(
              builder: (context, dims) {
                final width =
                    dims.maxWidth < 300 ||
                        MediaQuery.textScalerOf(context).scale(16) > 21
                    ? dims.maxWidth
                    : (dims.maxWidth - 10) / 2;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final item in items)
                      SizedBox(width: width, child: _item(item, compact: true)),
                  ],
                );
              },
            )
          else
            for (final item in items) _item(item),
        ],
      );
    },
  );

  Widget _select(ValueNotifier<String> current, List<String> values) =>
      DropdownButton<String>(
        value: current.value,
        items: [
          for (final v in values) DropdownMenuItem(value: v, child: Text(v)),
        ],
        onChanged: (v) {
          if (v != null) setState(() => current.value = v);
        },
      );

  Widget _item(_Entry item, {bool compact = false}) {
    final label = item.closed
        ? (widget.module == _market
              ? 'Sold'
              : widget.module == _events
              ? 'Canceled'
              : 'Resolved')
        : item.draft
        ? 'Draft'
        : item.eventStatus.isNotEmpty
        ? item.eventStatus
        : item.tag;
    return _Card(
      child: InkWell(
        onTap: () =>
            _open(context, _EntryDetail(widget.module, item, widget.data)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (compact) ...[
              _cover(item.icon, widget.module.tint),
              const SizedBox(height: 10),
            ],
            Text(
              label,
              style: const TextStyle(
                color: _green,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            if (item.price case final price?)
              Text(
                price,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (!compact) const Icon(Icons.chevron_right),
              ],
            ),
            Text(item.meta, style: const TextStyle(color: _muted)),
          ],
        ),
      ),
    );
  }
}
