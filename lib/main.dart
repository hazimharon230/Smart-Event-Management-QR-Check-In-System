import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

void main() {
  runApp(const GatherApp());
}

const _ink = Color(0xFF172B4D);
const _muted = Color(0xFF77839A);
const _brand = Color(0xFF536DFE);
const _canvas = Color(0xFFF6F7FB);

class GatherApp extends StatelessWidget {
  const GatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gather',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _brand,
          primary: _brand,
          surface: Colors.white,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: _canvas,
          foregroundColor: _ink,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const EventHomePage(),
    );
  }
}

class EventInfo {
  const EventInfo({
    required this.id,
    required this.title,
    required this.organizer,
    required this.date,
    required this.time,
    required this.venue,
    required this.category,
    required this.attendees,
    required this.color,
    required this.icon,
  });

  final String id;
  final String title;
  final String organizer;
  final String date;
  final String time;
  final String venue;
  final String category;
  final String attendees;
  final Color color;
  final IconData icon;
}

const _events = [
  EventInfo(
    id: 'design-week',
    title: 'Design Week 2026',
    organizer: 'Creative Society',
    date: 'OCT 24',
    time: '6:30 PM',
    venue: 'The Glasshouse, Brooklyn',
    category: 'DESIGN',
    attendees: '248 going',
    color: Color(0xFFE5E8FF),
    icon: Icons.design_services_rounded,
  ),
  EventInfo(
    id: 'founders-night',
    title: 'Founders & Friends',
    organizer: 'Startup Circle',
    date: 'OCT 28',
    time: '7:00 PM',
    venue: 'Spring Studios, New York',
    category: 'NETWORKING',
    attendees: '126 going',
    color: Color(0xFFFFE8D8),
    icon: Icons.lightbulb_outline_rounded,
  ),
  EventInfo(
    id: 'run-club',
    title: 'Sunday Run Club',
    organizer: 'Miles Together',
    date: 'NOV 02',
    time: '8:00 AM',
    venue: 'Prospect Park, Brooklyn',
    category: 'WELLNESS',
    attendees: '84 going',
    color: Color(0xFFDDF5EA),
    icon: Icons.directions_run_rounded,
  ),
];

class EventHomePage extends StatefulWidget {
  const EventHomePage({super.key});

  @override
  State<EventHomePage> createState() => _EventHomePageState();
}

class _EventHomePageState extends State<EventHomePage> {
  int _selectedTab = 0;
  final Set<String> _bookedEventIds = {'design-week', 'founders-night'};

  void _openScanner() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AttendanceScannerPage()),
    );
  }

  void _toggleBooking(EventInfo event) {
    setState(() {
      if (!_bookedEventIds.add(event.id)) {
        _bookedEventIds.remove(event.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _DashboardContent(
        bookedEvents: _events
            .where((event) => _bookedEventIds.contains(event.id))
            .toList(),
        onExplore: () => setState(() => _selectedTab = 1),
        onScan: _openScanner,
      ),
      EventsContent(
        bookedEventIds: _bookedEventIds,
        onToggleBooking: _toggleBooking,
      ),
      TicketsContent(
        events: _events
            .where((event) => _bookedEventIds.contains(event.id))
            .toList(),
        onScan: _openScanner,
      ),
      const ProfileContent(),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: 'Open menu',
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Row(
          children: [
            const Icon(Icons.bubble_chart_rounded, color: _brand, size: 25),
            const SizedBox(width: 7),
            Text(
              'gather',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
                color: _ink,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('You’re all caught up!')),
            ),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFE6E9FF),
              child: Text(
                'A',
                style: TextStyle(
                  color: _brand,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: _AppDrawer(
        onSelect: (index) {
          setState(() => _selectedTab = index);
          Navigator.of(context).pop();
        },
      ),
      body: IndexedStack(index: _selectedTab, children: pages),
      floatingActionButton: FloatingActionButton(
        key: const Key('scan-fab'),
        onPressed: _openScanner,
        tooltip: 'Scan QR to check in',
        backgroundColor: _brand,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.qr_code_scanner_rounded, size: 27),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _BottomNavigation(
        selectedIndex: _selectedTab,
        onSelect: (index) => setState(() => _selectedTab = index),
      ),
    );
  }
}

class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation({
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: Colors.white,
      elevation: 8,
      notchMargin: 8,
      shape: const CircularNotchedRectangle(),
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              label: 'Home',
              icon: Icons.home_rounded,
              selected: selectedIndex == 0,
              onTap: () => onSelect(0),
            ),
            _NavItem(
              key: const Key('nav-events'),
              label: 'Explore',
              icon: Icons.explore_outlined,
              selected: selectedIndex == 1,
              onTap: () => onSelect(1),
            ),
            const SizedBox(width: 54),
            _NavItem(
              key: const Key('nav-tickets'),
              label: 'Tickets',
              icon: Icons.confirmation_number_outlined,
              selected: selectedIndex == 2,
              onTap: () => onSelect(2),
            ),
            _NavItem(
              label: 'Profile',
              icon: Icons.person_outline_rounded,
              selected: selectedIndex == 3,
              onTap: () => onSelect(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? _brand : _muted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 62,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({required this.onSelect});

  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 26),
              child: Row(
                children: [
                  const Icon(
                    Icons.bubble_chart_rounded,
                    color: _brand,
                    size: 34,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'gather',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: _ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            _DrawerItem(
              label: 'Home',
              icon: Icons.home_outlined,
              onTap: () => onSelect(0),
            ),
            _DrawerItem(
              label: 'Explore events',
              icon: Icons.explore_outlined,
              onTap: () => onSelect(1),
            ),
            _DrawerItem(
              label: 'My tickets',
              icon: Icons.confirmation_number_outlined,
              onTap: () => onSelect(2),
            ),
            _DrawerItem(
              label: 'Profile',
              icon: Icons.person_outline_rounded,
              onTap: () => onSelect(3),
            ),
            const Spacer(),
            const Divider(height: 1),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Find your people. Make a plan.',
                style: TextStyle(color: _muted, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: _muted),
      title: Text(label, style: const TextStyle(color: _ink)),
      onTap: onTap,
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.bookedEvents,
    required this.onExplore,
    required this.onScan,
  });

  final List<EventInfo> bookedEvents;
  final VoidCallback onExplore;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final nextEvent = bookedEvents.isEmpty ? null : bookedEvents.first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Text(
          'MONDAY, OCTOBER 19',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: _muted,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Good morning, Alex 👋',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: _ink,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Your next great memory starts here.',
          style: TextStyle(color: _muted, fontSize: 14),
        ),
        const SizedBox(height: 22),
        _CheckInBanner(onScan: onScan),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Your next event',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: _ink,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextButton(
              onPressed: onExplore,
              child: const Text('See all'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (nextEvent != null)
          _FeaturedEventCard(event: nextEvent, onScan: onScan)
        else
          _EmptyEventsCard(onExplore: onExplore),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Happening near you',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: _ink,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextButton(onPressed: onExplore, child: const Text('Explore')),
          ],
        ),
        const SizedBox(height: 4),
        ..._events.take(2).map(
          (event) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _CompactEventCard(event: event),
          ),
        ),
      ],
    );
  }
}

class _CheckInBanner extends StatelessWidget {
  const _CheckInBanner({required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF536DFE), Color(0xFF7C62F7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _brand.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'QUICK CHECK-IN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'At the event?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Scan the event QR to mark your attendance.',
                  style: TextStyle(
                    color: Color(0xFFE8E9FF),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: onScan,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _brand,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 17),
                  label: const Text(
                    'Scan to check in',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.qr_code_2_rounded,
              color: Colors.white,
              size: 54,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedEventCard extends StatelessWidget {
  const _FeaturedEventCard({required this.event, required this.onScan});

  final EventInfo event;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _ink.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 112,
            width: double.infinity,
            color: event.color,
            child: Stack(
              children: [
                Positioned(
                  right: 18,
                  top: -28,
                  child: Icon(
                    event.icon,
                    size: 150,
                    color: _brand.withValues(alpha: 0.13),
                  ),
                ),
                Positioned(
                  left: 16,
                  top: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      event.date,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.category,
                  style: const TextStyle(
                    color: _brand,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  event.title,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 15,
                      color: _muted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${event.time}  ·  ${event.venue}',
                      style: const TextStyle(color: _muted, fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onScan,
                    icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                    label: const Text('Scan event QR to check in'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _brand,
                      side: BorderSide(color: _brand.withValues(alpha: 0.25)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyEventsCard extends StatelessWidget {
  const _EmptyEventsCard({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.event_available_rounded, color: _brand, size: 30),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'You have no upcoming events yet.',
              style: TextStyle(color: _ink),
            ),
          ),
          TextButton(onPressed: onExplore, child: const Text('Find one')),
        ],
      ),
    );
  }
}

class _CompactEventCard extends StatelessWidget {
  const _CompactEventCard({required this.event});

  final EventInfo event;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: event.color,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(event.icon, color: _brand, size: 27),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${event.date}  ·  ${event.attendees}',
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: _muted),
        ],
      ),
    );
  }
}

class EventsContent extends StatelessWidget {
  const EventsContent({
    super.key,
    required this.bookedEventIds,
    required this.onToggleBooking,
  });

  final Set<String> bookedEventIds;
  final ValueChanged<EventInfo> onToggleBooking;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Text(
          'Explore events',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: _ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Good things happen when we get together.',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const TextField(
            decoration: InputDecoration(
              hintText: 'Search events, places, people',
              icon: Icon(Icons.search_rounded, color: _muted),
              border: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(height: 18),
        ..._events.map(
          (event) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _EventListingCard(
              event: event,
              isBooked: bookedEventIds.contains(event.id),
              onToggleBooking: () => onToggleBooking(event),
            ),
          ),
        ),
      ],
    );
  }
}

class _EventListingCard extends StatelessWidget {
  const _EventListingCard({
    required this.event,
    required this.isBooked,
    required this.onToggleBooking,
  });

  final EventInfo event;
  final bool isBooked;
  final VoidCallback onToggleBooking;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: _ink.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: event.color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(event.icon, color: _brand, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.category,
                      style: const TextStyle(
                        color: _brand,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      event.title,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      event.organizer,
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Text(
                event.date,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: _muted, size: 16),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  event.venue,
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ),
              Text(
                event.attendees,
                style: const TextStyle(color: _muted, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: Key('event-action-${event.id}'),
              onPressed: onToggleBooking,
              style: FilledButton.styleFrom(
                backgroundColor: isBooked ? const Color(0xFFEEF0FF) : _brand,
                foregroundColor: isBooked ? _brand : Colors.white,
              ),
              child: Text(isBooked ? 'Added to tickets' : 'Get a ticket'),
            ),
          ),
        ],
      ),
    );
  }
}

class TicketsContent extends StatelessWidget {
  const TicketsContent({super.key, required this.events, required this.onScan});

  final List<EventInfo> events;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Text(
          'My tickets',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: _ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Your plans, all in one place.',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 20),
        if (events.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.confirmation_number_outlined,
                  color: _brand,
                  size: 42,
                ),
                SizedBox(height: 12),
                Text(
                  'No tickets yet',
                  style: TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Explore events and save your next outing.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted),
                ),
              ],
            ),
          )
        else
          ...events.map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _TicketCard(event: event, onScan: onScan),
            ),
          ),
      ],
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.event, required this.onScan});

  final EventInfo event;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: event.color,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(event.icon, color: _brand),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${event.date}  ·  ${event.time}',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.verified_rounded, color: Color(0xFF39A878)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1),
          ),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: _muted, size: 17),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  event.venue,
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onScan,
              icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
              label: const Text('Scan event QR to check in'),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileContent extends StatelessWidget {
  const ProfileContent({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Text(
          'Your profile',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: _ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            children: [
              CircleAvatar(
                radius: 38,
                backgroundColor: Color(0xFFE6E9FF),
                child: Text(
                  'A',
                  style: TextStyle(
                    color: _brand,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Alex Morgan',
                style: TextStyle(
                  color: _ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'alex.morgan@example.com',
                style: TextStyle(color: _muted, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const _ProfileOption(
          icon: Icons.notifications_outlined,
          label: 'Notifications',
        ),
        const _ProfileOption(
          icon: Icons.favorite_border_rounded,
          label: 'Saved events',
        ),
        const _ProfileOption(
          icon: Icons.help_outline_rounded,
          label: 'Help & support',
        ),
      ],
    );
  }
}

class _ProfileOption extends StatelessWidget {
  const _ProfileOption({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: Icon(icon, color: _muted),
        title: Text(
          label,
          style: const TextStyle(color: _ink, fontWeight: FontWeight.w600),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: _muted),
      ),
    );
  }
}

class AttendanceScannerPage extends StatefulWidget {
  const AttendanceScannerPage({super.key});

  @override
  State<AttendanceScannerPage> createState() => _AttendanceScannerPageState();
}

class _AttendanceScannerPageState extends State<AttendanceScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  String? _scannedValue;
  bool _cameraError = false;

  Future<void> _handleDetection(BarcodeCapture capture) async {
    if (_scannedValue != null) return;
    final value = capture.barcodes
        .map((barcode) => barcode.rawValue)
        .whereType<String>()
        .firstOrNull;
    if (value == null || value.isEmpty) return;

    setState(() => _scannedValue = value);
    await _controller.stop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10131D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF10131D),
        foregroundColor: Colors.white,
        title: const Text('Scan event QR'),
        actions: [
          IconButton(
            tooltip: 'Switch camera',
            onPressed: () => _controller.switchCamera(),
            icon: const Icon(Icons.cameraswitch_outlined),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (!_cameraError)
            MobileScanner(
              controller: _controller,
              onDetect: _handleDetection,
              errorBuilder: (context, error) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) setState(() => _cameraError = true);
                });
                return const SizedBox.shrink();
              },
            ),
          if (_scannedValue == null && !_cameraError)
            _ScannerOverlay(onClose: () => Navigator.of(context).pop()),
          if (_cameraError)
            _CameraError(onRetry: () {
              setState(() => _cameraError = false);
              _controller.start();
            }),
          if (_scannedValue != null)
            _AttendanceConfirmation(
              scannedValue: _scannedValue!,
              onDone: () => Navigator.of(context).pop(),
            ),
        ],
      ),
    );
  }
}

class _ScannerOverlay extends StatelessWidget {
  const _ScannerOverlay({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 3),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: _ScanCorner(alignment: Alignment.topLeft),
                ),
                Align(
                  alignment: Alignment.topRight,
                  child: _ScanCorner(alignment: Alignment.topRight),
                ),
                Align(
                  alignment: Alignment.bottomLeft,
                  child: _ScanCorner(alignment: Alignment.bottomLeft),
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: _ScanCorner(alignment: Alignment.bottomRight),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Point your camera at the event QR code',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            'We’ll check you in as soon as it’s scanned.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFB5B8C3), fontSize: 13),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: TextButton.icon(
              onPressed: onClose,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              icon: const Icon(Icons.close_rounded),
              label: const Text('Cancel scan'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanCorner extends StatelessWidget {
  const _ScanCorner({required this.alignment});

  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final isLeft = alignment.x < 0;
    final isTop = alignment.y < 0;
    return Align(
      alignment: alignment,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border(
            top: isTop ? const BorderSide(color: _brand, width: 5) : BorderSide.none,
            bottom: !isTop
                ? const BorderSide(color: _brand, width: 5)
                : BorderSide.none,
            left: isLeft
                ? const BorderSide(color: _brand, width: 5)
                : BorderSide.none,
            right: !isLeft
                ? const BorderSide(color: _brand, width: 5)
                : BorderSide.none,
          ),
          borderRadius: BorderRadius.only(
            topLeft: isTop && isLeft ? const Radius.circular(18) : Radius.zero,
            topRight: isTop && !isLeft ? const Radius.circular(18) : Radius.zero,
            bottomLeft:
                !isTop && isLeft ? const Radius.circular(18) : Radius.zero,
            bottomRight:
                !isTop && !isLeft ? const Radius.circular(18) : Radius.zero,
          ),
        ),
      ),
    );
  }
}

class _AttendanceConfirmation extends StatelessWidget {
  const _AttendanceConfirmation({
    required this.scannedValue,
    required this.onDone,
  });

  final String scannedValue;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF10131D).withValues(alpha: 0.93),
      padding: const EdgeInsets.all(28),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 86,
              height: 86,
              decoration: const BoxDecoration(
                color: Color(0xFF2FBD83),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 50,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'You’re checked in!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your attendance has been recorded.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFB5B8C3), fontSize: 14),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                scannedValue,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFD8DCFF),
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onDone,
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF10131D),
      padding: const EdgeInsets.all(28),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.no_photography_outlined,
              color: Colors.white,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Camera unavailable',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Allow camera access in your device settings, then try again.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFB5B8C3)),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
