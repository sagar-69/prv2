part of 'main.dart';

Future<bool> _confirm(
  BuildContext context,
  String title,
  String body,
  String action,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Go back'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

Future<String?> _prompt(BuildContext context, String title, String label) =>
    Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => _PromptPage(title, label)),
    );

class _PromptPage extends StatefulWidget {
  const _PromptPage(this.title, this.label);
  final String title, label;
  @override
  State<_PromptPage> createState() => _PromptPageState();
}

class _PromptPageState extends State<_PromptPage> {
  final _text = TextEditingController();
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Page(
    title: widget.title,
    children: [
      TextField(
        controller: _text,
        autofocus: true,
        maxLength: 300,
        maxLines: 3,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: widget.label),
      ),
      FilledButton(
        onPressed: _text.text.trim().isEmpty
            ? null
            : () => Navigator.pop(context, _text.text.trim()),
        child: const Text('Submit'),
      ),
    ],
  );
}

class _EntryForm extends StatefulWidget {
  const _EntryForm(this.data, {this.module, this.item});
  final _CampusData data;
  final _CampusModule? module;
  final _Entry? item;
  @override
  State<_EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<_EntryForm> {
  late final title = TextEditingController(text: widget.item?.title);
  late final details = TextEditingController(text: widget.item?.body);
  late final location = TextEditingController(text: widget.item?.meta);
  late final price = TextEditingController(
    text: widget.item?.price?.replaceFirst('₹', ''),
  );
  late String tag = widget.item?.tag ?? tags.first;
  late final photos = List<String>.of(widget.item?.photos ?? []);
  final form = GlobalKey<FormState>();
  List<String> get tags => switch (widget.module) {
    _market => ['Books', 'Electronics', 'Hostel essentials'],
    _lost => ['Lost', 'Found'],
    _ann => ['Academic', 'Campus services'],
    _events => ['Upcoming', 'Full', 'Past'],
    _ => ['Campus life', 'Question', 'Campus update'],
  };

  @override
  void dispose() {
    title.dispose();
    details.dispose();
    location.dispose();
    price.dispose();
    super.dispose();
  }

  void submit({bool draft = false}) {
    if (!form.currentState!.validate()) return;
    final data = widget.data;
    final module = widget.module;
    if ((module == _events || module == _ann) && !data.admin) return;
    final entries = module == null ? data.feed : data.entries[module]!;
    final old = widget.item;
    final item = _Entry(
      title.text.trim(),
      tag,
      module == null ? '${data.name} · Just now' : location.text.trim(),
      details.text.trim(),
      module?.icon ?? Icons.forum_outlined,
      mine: true,
      price: module == _market ? '₹${price.text.trim()}' : null,
    )..draft = draft;
    if (old != null) {
      old
        ..title = item.title
        ..tag = item.tag
        ..meta = item.meta
        ..body = item.body
        ..price = item.price
        ..draft = item.draft
        ..photos.clear()
        ..photos.addAll(photos);
    } else {
      item.photos.addAll(photos);
      entries.insert(0, item);
    }
    data.changed();
    Navigator.pop(context);
    _feedback(
      context,
      draft
          ? 'Draft saved in preview'
          : old == null
          ? 'Published in preview'
          : 'Changes saved',
    );
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    final module = widget.module;
    final name = switch (module) {
      _market => 'Sell an item',
      _lost => 'Report an item',
      _ann => 'Write announcement',
      _events => 'Create event',
      _ => 'Write a post',
    };
    return Scaffold(
      appBar: AppBar(title: Text(widget.item == null ? name : 'Edit entry')),
      body: Form(
        key: form,
        child: _Content(
          children: [
            if (module == _market)
              const Text(
                'Campus classifieds. Students chat directly; no payments or orders in UniVerse.',
              ),
            if (module == _lost)
              const Text(
                'Use a campus area, not a room number. Keep identifying details private.',
              ),
            TextFormField(
              controller: title,
              maxLength: 80,
              validator: _required,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            DropdownButtonFormField<String>(
              initialValue: tag,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final t in tags)
                  DropdownMenuItem(value: t, child: Text(t)),
              ],
              onChanged: (v) => setState(() => tag = v ?? tag),
            ),
            if (module != null)
              TextFormField(
                controller: location,
                validator: _required,
                decoration: InputDecoration(
                  labelText: switch (module) {
                    _events => 'Date, time and venue',
                    _ann => 'Publishing office',
                    _market => 'Condition and campus pickup area',
                    _ => 'Campus area',
                  },
                ),
              ),
            if (module == _market)
              TextFormField(
                controller: price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Asking price (₹)',
                ),
                validator: (v) => (int.tryParse(v?.trim() ?? '') ?? -1) >= 0
                    ? null
                    : 'Enter a valid price',
              ),
            TextFormField(
              controller: details,
              validator: _required,
              maxLength: 600,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Details'),
            ),
            if (module == _market || module == _lost) ...[
              OutlinedButton.icon(
                onPressed: photos.length == 3
                    ? null
                    : () => setState(
                        () => photos.add('Sample photo ${photos.length + 1}'),
                      ),
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Attach sample photo'),
              ),
              for (final photo in photos)
                InputChip(
                  label: Text(photo),
                  avatar: const Icon(Icons.image_outlined),
                  onDeleted: () => setState(() => photos.remove(photo)),
                ),
            ],
            FilledButton(
              onPressed: submit,
              child: Text(widget.item == null ? 'Publish' : 'Save changes'),
            ),
            if (module == _market)
              OutlinedButton(
                onPressed: () => submit(draft: true),
                child: const Text('Save draft'),
              ),
          ],
        ),
      ),
    );
  }
}

class _EntryDetail extends StatelessWidget {
  const _EntryDetail(this.module, this.item, this.data);
  final _CampusModule module;
  final _Entry item;
  final _CampusData data;

  void _chat(BuildContext context, String name, {bool room = false}) => _open(
    context,
    _ThreadPage(data.thread(name, item.title, room: room), data),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: data,
    builder: (context, _) => _Page(
      title: module.title,
      children: [
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _cover(item.icon, module.tint, height: 116),
              const SizedBox(height: 12),
              Text(
                item.tag.toUpperCase(),
                style: const TextStyle(
                  color: _green,
                  fontWeight: FontWeight.w700,
                ),
              ),
              _section(context, item.title),
              Text(item.meta, style: const TextStyle(color: _muted)),
              if (item.price case final price?)
                Text(
                  price,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              const SizedBox(height: 10),
              Text(item.body),
              if (item.photos.isNotEmpty &&
                  (module == _market || module == _lost))
                Wrap(
                  spacing: 8,
                  children: [
                    for (final photo in item.photos)
                      Chip(
                        label: Text(photo),
                        avatar: const Icon(Icons.image_outlined),
                      ),
                  ],
                ),
              if (item.draft) const Chip(label: Text('Draft')),
              if (item.closed)
                Chip(
                  label: Text(
                    module == _market
                        ? 'Sold'
                        : module == _events
                        ? 'Canceled'
                        : 'Resolved',
                  ),
                ),
            ],
          ),
        ),
        if (module == _market || module == _ann || module == _study)
          OutlinedButton.icon(
            onPressed: () {
              item.saved = !item.saved;
              data.changed();
            },
            icon: Icon(item.saved ? Icons.bookmark : Icons.bookmark_outline),
            label: Text(item.saved ? 'Remove bookmark' : 'Save'),
          ),
        if (module == _market) ..._marketActions(context),
        if (module == _lost) ..._lostActions(context),
        if (module == _events) ..._eventActions(context),
        if (module == _ann && data.admin && item.mine)
          OutlinedButton(
            onPressed: () =>
                _open(context, _EntryForm(data, module: module, item: item)),
            child: const Text('Edit notice'),
          ),
        if (module == _study)
          FilledButton(
            onPressed: () => _open(
              context,
              _Page(
                title: 'Resource preview',
                children: [
                  _section(context, item.title),
                  Text(item.meta),
                  _Card(child: Text(item.body)),
                  const Text(
                    'Sample material only. No PDF or offline copy was provided.',
                  ),
                  OutlinedButton(
                    onPressed: () {
                      item.saved = true;
                      data.changed();
                      _feedback(context, 'Bookmarked in preview');
                    },
                    child: const Text('Bookmark resource'),
                  ),
                ],
              ),
            ),
            child: const Text('Open preview'),
          ),
        if (module == _rooms)
          FilledButton(
            onPressed: () => _chat(context, item.title, room: true),
            child: const Text('Join room with alias'),
          ),
        if (module != _study)
          TextButton(
            onPressed: () async {
              final reason = await _prompt(
                context,
                'Report to moderation',
                'Why are you reporting this?',
              );
              if (reason == null || !context.mounted) return;
              data.reports.add('${item.title}: $reason');
              data.changed();
              _feedback(context, 'Report saved in this demo');
            },
            child: const Text('Report content'),
          ),
      ],
    ),
  );

  List<Widget> _marketActions(BuildContext context) => [
    if (!item.mine && !item.closed && !item.draft)
      FilledButton.icon(
        onPressed: () => _chat(context, 'Campus seller'),
        icon: const Icon(Icons.chat_bubble_outline),
        label: const Text('Chat with seller'),
      ),
    if (item.mine) ...[
      if (!item.closed)
        OutlinedButton(
          onPressed: () =>
              _open(context, _EntryForm(data, module: module, item: item)),
          child: Text(item.draft ? 'Edit or publish draft' : 'Edit listing'),
        ),
      if (!item.draft)
        OutlinedButton(
          onPressed: () => _chat(context, 'Campus buyer'),
          child: const Text('Open buyer chat'),
        ),
      if (!item.closed && !item.draft)
        FilledButton(
          onPressed: () async {
            if (await _confirm(
              context,
              'Mark as sold?',
              'The listing leaves browse. Existing chats stay open. No order or payment is created.',
              'Mark sold',
            )) {
              item.closed = true;
              data.changed();
            }
          },
          child: const Text('Mark sold'),
        ),
    ],
    const Text(
      'Chat only. There is no checkout, payment, or delivery in UniVerse.',
    ),
  ];

  List<Widget> _lostActions(BuildContext context) => [
    if (!item.closed && !item.mine)
      FilledButton(
        onPressed: () async {
          final found = item.tag == 'Found';
          final text = await _prompt(
            context,
            found ? 'Private ownership claim' : 'Private tip',
            found
                ? 'Describe proof only the owner would know'
                : 'Share a helpful lead',
          );
          if (text == null || !context.mounted) return;
          (found ? item.claims : item.tips).add(text);
          data.notice(
            found
                ? 'Private claim sent for ${item.title}'
                : 'Private tip sent for ${item.title}',
          );
          _feedback(
            context,
            found
                ? 'Claim sent. Wait for the finder to review it.'
                : 'Tip sent privately in demo',
          );
        },
        child: Text(
          item.tag == 'Found' ? 'Claim this item' : 'Send a private tip',
        ),
      ),
    if (item.mine) ...[
      if (item.tag == 'Found')
        OutlinedButton(
          onPressed: () => _open(context, _ClaimsPage(item, data)),
          child: const Text('Review private claims'),
        ),
      if (item.tag == 'Lost')
        OutlinedButton(
          onPressed: () => _open(
            context,
            _Page(
              title: 'Private tips',
              children: [
                if (item.tips.isEmpty)
                  const _Card(child: Text('No private tips yet.')),
                for (final tip in item.tips) _Card(child: Text(tip)),
              ],
            ),
          ),
          child: const Text('Review private tips'),
        ),
      if (item.claimAccepted)
        OutlinedButton(
          onPressed: () => _chat(context, 'Pickup chat'),
          child: const Text('Open pickup chat'),
        ),
      if (!item.closed)
        FilledButton(
          onPressed: () async {
            if (await _confirm(
              context,
              'Confirm item returned?',
              'Close the report only after the item has been handed back.',
              'Confirm return',
            )) {
              item.closed = true;
              data.changed();
            }
          },
          child: const Text('Confirm return'),
        ),
    ],
  ];

  List<Widget> _eventActions(BuildContext context) => [
    if (!item.closed && item.tag != 'Past') ...[
      if (item.eventStatus.isEmpty)
        FilledButton(
          onPressed: () async {
            final full = item.tag == 'Full';
            final action = full ? 'Join waitlist' : 'Confirm free spot';
            if (await _confirm(
              context,
              action,
              full
                  ? 'A waitlist entry is not a registration.'
                  : 'Reserve a free demo spot. No tickets or payment.',
              action,
            )) {
              item.eventStatus = full ? 'Waitlisted' : 'Registered';
              data.notice('${item.title}: ${item.eventStatus}');
            }
          },
          child: Text(
            item.tag == 'Full' ? 'Join waitlist' : 'Confirm free spot',
          ),
        )
      else ...[
        Text('Your status: ${item.eventStatus}'),
        if (item.eventOffer && item.eventStatus == 'Waitlisted')
          FilledButton(
            onPressed: () {
              item.eventStatus = 'Registered';
              item.eventOffer = false;
              data.notice('Waitlist spot accepted: ${item.title}');
            },
            child: const Text('Accept available spot'),
          ),
        OutlinedButton(
          onPressed: () async {
            if (await _confirm(
              context,
              'Cancel your place?',
              'This removes you from the attendee list or waitlist.',
              'Cancel my place',
            )) {
              item.eventStatus = '';
              item.eventOffer = false;
              data.changed();
            }
          },
          child: const Text('Cancel my place'),
        ),
      ],
    ],
    OutlinedButton.icon(
      onPressed: () => _open(context, _EventGallery(item, data)),
      icon: const Icon(Icons.photo_library_outlined),
      label: const Text('Event photos'),
    ),
    if (data.admin && !item.closed) ...[
      OutlinedButton(
        onPressed: () =>
            _open(context, _EntryForm(data, module: module, item: item)),
        child: const Text('Edit event'),
      ),
      if (item.eventStatus == 'Waitlisted' && !item.eventOffer)
        OutlinedButton(
          onPressed: () {
            item.eventOffer = true;
            data.notice('A demo spot opened: ${item.title}');
          },
          child: const Text('Offer demo waitlist spot'),
        ),
      if (item.tag != 'Past')
        OutlinedButton(
          onPressed: () async {
            if (await _confirm(
              context,
              'Cancel this event?',
              'Sign-ups close. The demo adds a campus notification.',
              'Cancel event',
            )) {
              item.closed = true;
              data.notice('Canceled: ${item.title}');
            }
          },
          child: const Text('Cancel event'),
        ),
    ],
  ];
}

class _ClaimsPage extends StatelessWidget {
  const _ClaimsPage(this.item, this.data);
  final _Entry item;
  final _CampusData data;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: data,
    builder: (context, _) => _Page(
      title: 'Private claims',
      children: [
        const Text(
          'Only the finder can review proof in this demo. Don’t include contact details.',
        ),
        if (item.claims.isEmpty) const _Card(child: Text('No pending claims.')),
        for (final claim in item.claims)
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(claim),
                if (!item.claimAccepted && !item.closed)
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: () {
                          item.claims.remove(claim);
                          data.changed();
                        },
                        child: const Text('Decline'),
                      ),
                      FilledButton(
                        onPressed: () {
                          item.claimAccepted = true;
                          data.notice('Claim accepted: ${item.title}');
                        },
                        child: const Text('Approve claim'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        if (item.claimAccepted)
          FilledButton(
            onPressed: () => _open(
              context,
              _ThreadPage(data.thread('Pickup chat', item.title), data),
            ),
            child: const Text('Arrange pickup'),
          ),
      ],
    ),
  );
}

class _EventGallery extends StatelessWidget {
  const _EventGallery(this.item, this.data);
  final _Entry item;
  final _CampusData data;
  Future<void> _choosePhoto(BuildContext context) async {
    if (!data.admin || item.closed || item.photos.length >= 12) return;
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 82,
        requestFullMetadata: false,
      );
      if (file == null || !context.mounted || !data.admin || item.closed)
        return;
      if (await file.length() > 8 * 1024 * 1024) {
        if (context.mounted) _feedback(context, 'Choose an image under 8 MB.');
        return;
      }
      final bytes = await file.readAsBytes();
      if (!context.mounted ||
          !data.admin ||
          item.closed ||
          item.photos.length >= 12)
        return;
      final label = 'Event photo ${DateTime.now().microsecondsSinceEpoch}';
      item.photos.add(label);
      item.photoBytes[label] = bytes;
      data.changed();
      _feedback(context, 'Photo added to this device’s demo gallery');
    } on Exception {
      if (context.mounted)
        _feedback(context, 'Could not open the photo picker. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: data,
    builder: (context, _) => _Page(
      title: 'Event photos',
      children: [
        _section(context, item.title),
        if (item.photos.isEmpty)
          const _Card(child: Text('No photos published yet.')),
        for (final photo in item.photos)
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.photoBytes[photo] case final bytes?)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Image.memory(
                      bytes,
                      width: double.infinity,
                      height: 168,
                      fit: BoxFit.cover,
                      semanticLabel: 'Event photo',
                      errorBuilder: (_, _, _) =>
                          const Text('Could not display this image.'),
                    ),
                  )
                else
                  _cover(Icons.photo_outlined, _events.tint),
                const SizedBox(height: 8),
                Text(
                  item.photoBytes.containsKey(photo) ? 'Event photo' : photo,
                ),
                if (data.admin)
                  TextButton(
                    onPressed: () {
                      item.photos.remove(photo);
                      item.photoBytes.remove(photo);
                      data.changed();
                    },
                    child: const Text('Remove photo'),
                  ),
              ],
            ),
          ),
        if (data.admin && !item.closed && item.photos.length < 12) ...[
          FilledButton.icon(
            onPressed: () => _choosePhoto(context),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Choose event photo'),
          ),
          const Text(
            'Photos are previewed on this device only. Nothing uploads to a server.',
          ),
          OutlinedButton.icon(
            onPressed: () async {
              final caption = await _prompt(
                context,
                'Add sample event photo',
                'Photo caption',
              );
              if (caption != null &&
                  data.admin &&
                  !item.closed &&
                  item.photos.length < 12 &&
                  !item.photos.contains(caption)) {
                item.photos.add(caption);
                data.changed();
              }
            },
            icon: const Icon(Icons.add_a_photo_outlined),
            label: const Text('Add sample photo'),
          ),
        ],
      ],
    ),
  );
}

class _ThreadPage extends StatefulWidget {
  const _ThreadPage(this.thread, this.data);
  final _Thread thread;
  final _CampusData data;
  @override
  State<_ThreadPage> createState() => _ThreadPageState();
}

class _ThreadPageState extends State<_ThreadPage> {
  final input = TextEditingController();
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void send() {
    final message = input.text.trim();
    if (message.isEmpty || widget.thread.blocked) return;
    widget.thread.messages.add(message);
    input.clear();
    widget.data.changed();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.data,
    builder: (context, _) {
      final thread = widget.thread;
      return Scaffold(
        appBar: AppBar(
          title: Text(thread.title),
          actions: [
            PopupMenuButton<String>(
              onSelected: (action) async {
                if (action == 'Block') {
                  if (await _confirm(
                    context,
                    'Block this chat?',
                    'You won’t be able to send in this demo conversation.',
                    'Block chat',
                  )) {
                    thread.blocked = true;
                    widget.data.changed();
                  }
                } else {
                  final text = await _prompt(
                    context,
                    'Report conversation',
                    'Report reason',
                  );
                  if (text == null || !context.mounted) return;
                  widget.data.reports.add('${thread.title}: $text');
                  widget.data.changed();
                  _feedback(context, 'Report saved in demo');
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'Report',
                  child: Text('Report conversation'),
                ),
                if (!thread.room && !thread.blocked)
                  const PopupMenuItem(
                    value: 'Block',
                    child: Text('Block chat'),
                  ),
              ],
            ),
          ],
        ),
        body: _Content(
          children: [
            _Card(
              color: _mint,
              child: Text(
                thread.room
                    ? 'You’re posting as ${thread.title == 'Campus Commons' ? 'Emerald Finch' : 'Mint Sparrow'}. Group chat only.'
                    : 'About: ${thread.context}',
              ),
            ),
            if (thread.messages.isEmpty)
              Text(
                thread.blocked
                    ? 'Chat blocked.'
                    : thread.room
                    ? 'Start the group conversation.'
                    : 'Start a private demo conversation.',
              ),
            for (final text in thread.messages)
              Align(
                alignment: Alignment.centerRight,
                child: _Card(color: _mint, child: Text(text)),
              ),
            if (!thread.room &&
                !thread.blocked &&
                thread.messages.isEmpty &&
                thread.title == 'Campus seller')
              ActionChip(
                label: const Text('Is this still available?'),
                onPressed: () {
                  input.text = 'Hi, is this still available?';
                  setState(() {});
                },
              ),
            if (!thread.blocked) ...[
              TextField(
                controller: input,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => send(),
                maxLength: 300,
                decoration: const InputDecoration(labelText: 'Message'),
              ),
              FilledButton.icon(
                onPressed: input.text.trim().isEmpty ? null : send,
                icon: const Icon(Icons.send_outlined),
                label: const Text('Send message'),
              ),
            ] else
              const Text('Chat blocked'),
          ],
        ),
      );
    },
  );
}
