part of 'main.dart';

class _PostedRide {
  _PostedRide(this.from, this.to, this.departure, this.seats);
  final String from, to, departure;
  final int seats;
  bool canceled = false;
  String get route => '$from → $to';
}

class _RideForm extends StatefulWidget {
  const _RideForm(this.session);
  final DemoSession session;
  @override
  State<_RideForm> createState() => _RideFormState();
}

class _RideFormState extends State<_RideForm> {
  final from = TextEditingController(text: 'IIITG');
  final to = TextEditingController();
  final time = TextEditingController();
  final form = GlobalKey<FormState>();
  int seats = 2;
  @override
  void dispose() {
    from.dispose();
    to.dispose();
    time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Organize a shared cab')),
    body: Form(
      key: form,
      child: _Content(
        children: [
          const Text(
            'Post a shared cab so students can contact an organizer. UniVerse does not book cabs or collect fares.',
          ),
          for (final (label, controller) in [
            ('From', from),
            ('Destination', to),
            ('Departure day and time', time),
          ])
            TextFormField(
              controller: controller,
              validator: (v) => (v?.trim().isEmpty ?? true) ? 'Required' : null,
              decoration: InputDecoration(labelText: label),
              maxLength: 45,
            ),
          DropdownButtonFormField<int>(
            initialValue: seats,
            decoration: const InputDecoration(labelText: 'Open seats'),
            items: [
              for (var i = 1; i <= 4; i++)
                DropdownMenuItem(value: i, child: Text('$i')),
            ],
            onChanged: (v) => setState(() => seats = v ?? seats),
          ),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              widget.session.postedRides.add(
                _PostedRide(
                  from.text.trim(),
                  to.text.trim(),
                  time.text.trim(),
                  seats,
                ),
              );
              widget.session.notifyRideChanges();
              Navigator.pop(context);
              _feedback(context, 'Ride published in preview');
            },
            child: const Text('Publish ride'),
          ),
        ],
      ),
    ),
  );
}

class _MyRides extends StatelessWidget {
  const _MyRides(this.session);
  final DemoSession session;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) => _Page(
      title: 'My Rides',
      children: [
        _section(context, 'Requests and seats'),
        if (session.status == SeatStatus.available)
          const Text('No ride requests yet.'),
        if (session.status != SeatStatus.available)
          _Card(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('IIITG → Guwahati Airport'),
              subtitle: Text(switch (session.status) {
                SeatStatus.pending => 'Request sent · Seat not reserved',
                SeatStatus.confirmed => 'Seat confirmed',
                SeatStatus.declined => 'Request declined',
                _ => '',
              }),
              onTap: () => Navigator.of(context).pushNamed('/cab-pool/ride'),
            ),
          ),
        _section(context, 'Rides you posted'),
        if (session.postedRides.isEmpty) const Text('No rides posted.'),
        for (final ride in session.postedRides) _PostedRideCard(ride, session),
        FilledButton(
          onPressed: () => _open(context, _RideForm(session)),
          child: const Text('Organize a shared cab'),
        ),
      ],
    ),
  );
}

class _PostedRideCard extends StatelessWidget {
  const _PostedRideCard(this.ride, this.session);
  final _PostedRide ride;
  final DemoSession session;
  @override
  Widget build(BuildContext context) => _Card(
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(ride.route),
      subtitle: Text(
        ride.canceled ? 'Canceled' : '${ride.departure} · ${ride.seats} open',
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _open(
        context,
        ListenableBuilder(
          listenable: session,
          builder: (context, _) => _Page(
            title: 'Your shared cab',
            children: [
              _Banner(
                title: ride.route,
                body: ride.departure,
                icon: Icons.route_outlined,
              ),
              Text(ride.canceled ? 'Canceled' : '${ride.seats} seats open'),
              const Text(
                'You organized this ride. The sample airport ride shows how organizer approval and chat work.',
              ),
              if (!ride.canceled)
                OutlinedButton(
                  onPressed: () async {
                    if (await _confirm(
                      context,
                      'Cancel your ride?',
                      'It will leave the browse list and stay in My Rides.',
                      'Cancel ride',
                    )) {
                      ride.canceled = true;
                      session.notifyRideChanges();
                    }
                  },
                  child: const Text('Cancel ride'),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
