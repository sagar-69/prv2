part of 'main.dart';

class _CampusShell extends StatefulWidget {
  const _CampusShell({required this.session, required this.data});
  final DemoSession session;
  final _CampusData data;

  @override
  State<_CampusShell> createState() => _CampusShellState();
}

class _CampusShellState extends State<_CampusShell> {
  int selected = 0;
  static const _tabs = [
    'Community',
    'Explore',
    'Create',
    'Messages',
    'Profile',
  ];
  static const _icons = [
    Icons.home_outlined,
    Icons.explore_outlined,
    Icons.add_circle_outline,
    Icons.chat_bubble_outline,
    Icons.person_outline,
  ];
  _CampusData get data => widget.data;

  void _module(_CampusModule module) {
    if (module == _cab) {
      Navigator.of(context).pushNamed('/cab-pool');
    } else {
      _open(context, _ModulePage(module, data));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: data,
    builder: (context, _) {
      final List<Widget> items = switch (selected) {
        0 => [
          const _Banner(
            title: 'Your campus, connected',
            body: 'A place for campus conversations.',
            icon: Icons.groups_outlined,
          ),
          _Card(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(child: Icon(Icons.edit_outlined)),
              title: const Text('What’s happening on campus?'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(context, _EntryForm(data)),
            ),
          ),
          _ModuleTile(_rooms, () => _module(_rooms)),
          FilledButton(
            onPressed: () => setState(() => selected = 1),
            child: const Text('Explore campus'),
          ),
          _section(context, 'Community feed'),
          for (final post in data.feed) _FeedCard(post, data),
        ],
        1 => [
          const _Banner(
            title: 'Explore campus',
            body: 'Find the tools that bring students together.',
            icon: Icons.explore_outlined,
          ),
          for (final module in _exploreModules)
            _ModuleTile(module, () => _module(module)),
        ],
        2 => [
          const _Banner(
            title: 'Create something',
            body: 'Share what’s happening or help someone on campus.',
            icon: Icons.add_circle_outline,
          ),
          FilledButton(
            onPressed: () => _open(context, _EntryForm(data)),
            child: const Text('Write a post'),
          ),
          OutlinedButton(
            onPressed: () => _open(context, _EntryForm(data, module: _market)),
            child: const Text('Sell an item'),
          ),
          OutlinedButton(
            onPressed: () => _open(context, _EntryForm(data, module: _lost)),
            child: const Text('Report an item'),
          ),
          OutlinedButton(
            onPressed: () => _open(context, _RideForm(widget.session)),
            child: const Text('Organize a shared cab'),
          ),
          if (data.admin) ...[
            OutlinedButton(
              onPressed: () =>
                  _open(context, _EntryForm(data, module: _events)),
              child: const Text('Create event'),
            ),
            OutlinedButton(
              onPressed: () => _open(context, _EntryForm(data, module: _ann)),
              child: const Text('Write announcement'),
            ),
          ],
        ],
        3 => [
          const _Banner(
            title: 'Your conversations',
            body: 'Private messages stay attached to the listing or ride.',
            icon: Icons.chat_bubble_outline,
          ),
          ListenableBuilder(
            listenable: widget.session,
            builder: (context, _) =>
                widget.session.status == SeatStatus.confirmed
                ? FilledButton(
                    onPressed: () =>
                        Navigator.of(context).pushNamed('/cab-pool/chat'),
                    child: const Text('Open ride chat'),
                  )
                : data.threads.where((t) => !t.room).isEmpty
                ? const _Card(
                    child: Text(
                      'No demo chats yet. Open a listing or confirm a Cab Pool seat.',
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          for (final thread in data.threads.where((t) => !t.room))
            _Card(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.chat_bubble_outline),
                title: Text(thread.title),
                subtitle: Text(thread.context),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(context, _ThreadPage(thread, data)),
              ),
            ),
        ],
        _ => [
          _Banner(title: data.name, body: data.bio, icon: Icons.person_outline),
          OutlinedButton(
            onPressed: () => _open(context, _ProfileEdit(data)),
            child: const Text('Edit profile'),
          ),
          _Card(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Demo admin mode'),
              subtitle: const Text(
                'Preview publishing and event gallery tools. Not real access control.',
              ),
              value: data.admin,
              onChanged: (v) {
                data.admin = v;
                data.changed();
              },
            ),
          ),
          _Card(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Notification badges'),
              value: data.alertsEnabled,
              onChanged: (v) {
                data.alertsEnabled = v;
                data.changed();
              },
            ),
          ),
          OutlinedButton(
            onPressed: () => _open(
              context,
              _ModulePage(_market, data, initialFilter: 'My listings'),
            ),
            child: const Text('My listings'),
          ),
          OutlinedButton(
            onPressed: () => _open(
              context,
              _ModulePage(_lost, data, initialFilter: 'My reports'),
            ),
            child: const Text('My reports'),
          ),
          OutlinedButton(
            onPressed: () => _open(
              context,
              _ModulePage(_events, data, initialFilter: 'My Events'),
            ),
            child: const Text('My Events'),
          ),
          OutlinedButton(
            onPressed: () async {
              if (!await _confirm(
                    context,
                    'Reset the preview?',
                    'Local posts, requests, chats and preferences will be cleared.',
                    'Reset and sign out',
                  ) ||
                  !context.mounted)
                return;
              widget.session.reset();
              data.reset();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(builder: (_) => const _LoginPage()),
                (_) => false,
              );
            },
            child: const Text('Reset preview and sign out'),
          ),
        ],
      };
      final unread =
          data.alertsEnabled && data.notifications.containsValue(false);
      return Scaffold(
        appBar: AppBar(
          title: selected == 0 ? const Text('UniVerse') : Text(_tabs[selected]),
          backgroundColor: _canvas,
          actions: [
            IconButton(
              tooltip: 'Campus search',
              onPressed: () => _open(
                context,
                _CampusSearch(data, () {
                  Navigator.of(context).pushNamed('/cab-pool');
                }),
              ),
              icon: const Icon(Icons.search),
            ),
            IconButton(
              tooltip: 'Notifications',
              onPressed: () => _open(context, _Notifications(data)),
              icon: Badge(
                isLabelVisible: unread,
                child: const Icon(Icons.notifications_none),
              ),
            ),
          ],
        ),
        body: _Content(key: ValueKey(selected), children: items),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selected,
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
          onDestinationSelected: (index) => setState(() => selected = index),
          destinations: [
            for (var i = 0; i < _tabs.length; i++)
              NavigationDestination(icon: Icon(_icons[i]), label: _tabs[i]),
          ],
        ),
      );
    },
  );
}

class _FeedCard extends StatelessWidget {
  const _FeedCard(this.post, this.data);
  final _Entry post;
  final _CampusData data;
  @override
  Widget build(BuildContext context) => _Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(post.meta, style: const TextStyle(color: _muted)),
        const SizedBox(height: 8),
        Text(
          post.title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        Text(post.body),
        if (!post.mine) ...[
          const SizedBox(height: 12),
          _cover(post.icon, _mint, height: 105),
        ],
        Wrap(
          children: [
            TextButton.icon(
              onPressed: () {
                post.liked = !post.liked;
                post.likes += post.liked ? 1 : -1;
                data.changed();
              },
              icon: Icon(post.liked ? Icons.favorite : Icons.favorite_border),
              label: Text('${post.likes}'),
            ),
            TextButton.icon(
              onPressed: () => _open(context, _PostReplies(post, data)),
              icon: const Icon(Icons.comment_outlined),
              label: Text('Reply (${post.replies.length})'),
            ),
            IconButton(
              tooltip: post.saved ? 'Unsave post' : 'Save post',
              onPressed: () {
                post.saved = !post.saved;
                data.changed();
              },
              icon: Icon(post.saved ? Icons.bookmark : Icons.bookmark_outline),
            ),
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'Share') {
                  await Clipboard.setData(
                    ClipboardData(text: '${post.title}\n${post.body}'),
                  );
                  if (context.mounted) _feedback(context, 'Post text copied');
                } else {
                  final reason = await _prompt(
                    context,
                    'Report post',
                    'Reason',
                  );
                  if (reason != null && context.mounted) {
                    data.reports.add('${post.title}: $reason');
                    data.changed();
                    _feedback(context, 'Report saved in demo');
                  }
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'Share',
                  child: Text('Copy post to share'),
                ),
                PopupMenuItem(value: 'Report', child: Text('Report post')),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}

class _PostReplies extends StatelessWidget {
  const _PostReplies(this.post, this.data);
  final _Entry post;
  final _CampusData data;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: data,
    builder: (context, _) => _Page(
      title: 'Post replies',
      children: [
        _section(context, post.title),
        Text(post.body),
        FilledButton(
          onPressed: () async {
            final reply = await _prompt(context, 'Reply to post', 'Your reply');
            if (reply != null) {
              post.replies.add(reply);
              data.changed();
            }
          },
          child: const Text('Write a reply'),
        ),
        if (post.replies.isEmpty) const Text('No replies yet.'),
        for (final text in post.replies) _Card(child: Text(text)),
      ],
    ),
  );
}

class _CampusSearch extends StatefulWidget {
  const _CampusSearch(this.data, this.openCab);
  final _CampusData data;
  final VoidCallback openCab;
  @override
  State<_CampusSearch> createState() => _CampusSearchState();
}

class _CampusSearchState extends State<_CampusSearch> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final matches = <Widget>[];
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      for (final module in [..._exploreModules, _rooms]) {
        if (module.title.toLowerCase().contains(q)) {
          matches.add(
            _ModuleTile(
              module,
              () => module == _cab
                  ? widget.openCab()
                  : _open(context, _ModulePage(module, widget.data)),
            ),
          );
        }
        for (final item in widget.data.entries[module] ?? const <_Entry>[]) {
          if (item.closed ||
              item.draft ||
              !'${item.title} ${item.tag} ${item.meta}'.toLowerCase().contains(
                q,
              ))
            continue;
          matches.add(
            _Card(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(item.title),
                subtitle: Text(module.title),
                onTap: () =>
                    _open(context, _EntryDetail(module, item, widget.data)),
              ),
            ),
          );
        }
      }
      for (final post in widget.data.feed.where(
        (p) => '${p.title} ${p.body}'.toLowerCase().contains(q),
      )) {
        matches.add(
          _Card(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(post.title),
              subtitle: const Text('Community'),
              onTap: () => _open(context, _PostReplies(post, widget.data)),
            ),
          ),
        );
      }
    }
    return _Page(
      title: 'Campus search',
      children: [
        TextField(
          autofocus: true,
          onChanged: (v) => setState(() => query = v),
          decoration: const InputDecoration(
            labelText: 'Search campus',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        if (q.isEmpty)
          const Text(
            'Search posts, listings, notices, events, study resources and rooms.',
          )
        else if (matches.isEmpty)
          const _Card(child: Text('No matches. Try a different keyword.')),
        ...matches,
      ],
    );
  }
}

class _Notifications extends StatelessWidget {
  const _Notifications(this.data);
  final _CampusData data;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: data,
    builder: (context, _) => _Page(
      title: 'Notifications',
      children: [
        if (data.notifications.isEmpty)
          const _Card(child: Text('You’re all caught up.')),
        if (data.notifications.containsValue(false))
          TextButton(
            onPressed: () {
              data.notifications.updateAll((_, _) => true);
              data.changed();
            },
            child: const Text('Mark all read'),
          ),
        for (final entry in data.notifications.entries.toList().reversed)
          _Card(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                entry.value
                    ? Icons.notifications_none
                    : Icons.notifications_active_outlined,
              ),
              title: Text(entry.key),
              subtitle: Text(entry.value ? 'Read' : 'New'),
              onTap: () {
                data.notifications[entry.key] = true;
                data.changed();
              },
            ),
          ),
      ],
    ),
  );
}

class _ProfileEdit extends StatefulWidget {
  const _ProfileEdit(this.data);
  final _CampusData data;
  @override
  State<_ProfileEdit> createState() => _ProfileEditState();
}

class _ProfileEditState extends State<_ProfileEdit> {
  late final name = TextEditingController(text: widget.data.name);
  late final bio = TextEditingController(text: widget.data.bio);
  @override
  void dispose() {
    name.dispose();
    bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Page(
    title: 'Edit profile',
    children: [
      TextField(
        controller: name,
        maxLength: 45,
        decoration: const InputDecoration(labelText: 'Display name'),
        onChanged: (_) => setState(() {}),
      ),
      TextField(
        controller: bio,
        maxLength: 80,
        decoration: const InputDecoration(labelText: 'Campus bio'),
      ),
      FilledButton(
        onPressed: name.text.trim().isEmpty
            ? null
            : () {
                widget.data.name = name.text.trim();
                widget.data.bio = bio.text.trim();
                widget.data.changed();
                Navigator.pop(context);
              },
        child: const Text('Save profile'),
      ),
    ],
  );
}
