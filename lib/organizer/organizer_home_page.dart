import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../database/database_helper.dart';
import '../models/event_model.dart';
import '../models/user_model.dart';
import 'event_participants_page.dart';
import '../services/session_service.dart';

class OrganizerHomePage extends StatefulWidget {
  const OrganizerHomePage({super.key, required this.user});

  final UserModel user;

  @override
  State<OrganizerHomePage> createState() => _OrganizerHomePageState();
}

class _OrganizerHomePageState extends State<OrganizerHomePage> {
  List<EventModel> _events = [];
  int? _selectedEventId;
  EventAnalytics? _analytics;
  bool _isLoading = true;
  bool _isExportingQrPdf = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh({int? selectEventId}) async {
    try {
      final events = await DatabaseHelper.instance.getEventsForOrganizer(
        widget.user.id!,
      );
      final selectedId =
          selectEventId ??
          (_selectedEventId != null &&
                  events.any((event) => event.id == _selectedEventId)
              ? _selectedEventId
              : events.isEmpty
              ? null
              : events.first.id);
      final analytics = selectedId == null
          ? null
          : await DatabaseHelper.instance.getEventAnalytics(selectedId);
      if (!mounted) return;
      setState(() {
        _events = events;
        _selectedEventId = selectedId;
        _analytics = analytics;
        _isLoading = false;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Could not load organizer data: $error';
      });
    }
  }

  Future<void> _openEventForm([EventModel? event]) async {
    final saved = await showDialog<EventModel>(
      context: context,
      builder: (_) =>
          _EventFormDialog(organizerId: widget.user.id!, event: event),
    );
    if (saved == null) return;
    try {
      final id = await DatabaseHelper.instance.saveEvent(saved);
      await _refresh(selectEventId: saved.id ?? id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(event == null ? 'Event created.' : 'Event updated.'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _deleteEvent(EventModel event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete event?'),
        content: Text('Delete "${event.title}" and its registrations?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await DatabaseHelper.instance.deleteEvent(event.id!, widget.user.id!);
      await _refresh();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _openScanner() async {
    final eventId = _selectedEventId;
    if (eventId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Create or select an event to scan tickets.'),
        ),
      );
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => OrganizerScannerPage(activeEventId: eventId),
      ),
    );
    await _refresh(selectEventId: eventId);
  }

  Future<void> _exportEventQrPdf(EventModel event) async {
    if (_isExportingQrPdf) return;
    setState(() => _isExportingQrPdf = true);
    try {
      final document = pw.Document();
      document.addPage(
        pw.Page(
          build: (_) => pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text(
                  event.title,
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 24),
                pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: eventQrCodeData(event.id!),
                  width: 260,
                  height: 260,
                ),
                pw.SizedBox(height: 16),
                pw.Text('Scan this QR code to check in to the event.'),
              ],
            ),
          ),
        ),
      );

      final fileName = event.title
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
          .replaceAll(RegExp(r'^-|-$'), '');
      await Printing.sharePdf(
        bytes: await document.save(),
        filename: '${fileName.isEmpty ? 'event' : fileName}-qr-code.pdf',
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not export event QR: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isExportingQrPdf = false);
    }
  }

  void _showEventQr(EventModel event) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => EventQrDisplayPage(event: event)),
    );
  }

  Future<void> _openParticipants(EventModel event) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => EventParticipantsPage(event: event)),
    );
    await _refresh(selectEventId: event.id);
  }

  Future<void> _selectEvent(int? eventId) async {
    if (eventId == null) return;
    final analytics = await DatabaseHelper.instance.getEventAnalytics(eventId);
    if (!mounted) return;
    setState(() {
      _selectedEventId = eventId;
      _analytics = analytics;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Organizer dashboard'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: SessionService.instance.signOut,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openEventForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Create event'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_loadError!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _refresh,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                children: [
                  Text(
                    'Welcome, ${widget.user.name}',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  const Text('Manage events and verify attendee passes.'),
                  const SizedBox(height: 20),
                  Text(
                    'Live event analytics',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  if (_events.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Create an event to see its analytics.'),
                      ),
                    )
                  else ...[
                    DropdownButtonFormField<int>(
                      initialValue: _selectedEventId,
                      decoration: const InputDecoration(
                        labelText: 'Selected event',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(),
                      ),
                      items: _events
                          .map(
                            (event) => DropdownMenuItem<int>(
                              value: event.id,
                              child: Text(
                                event.title,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _selectEvent,
                    ),
                    const SizedBox(height: 12),
                    _AnalyticsCard(analytics: _analytics),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _openScanner,
                        icon: const Icon(Icons.qr_code_scanner_rounded),
                        label: const Text('Scan attendee QR'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          final event = _events.firstWhere(
                            (item) => item.id == _selectedEventId,
                          );
                          _showEventQr(event);
                        },
                        icon: const Icon(Icons.qr_code_2_rounded),
                        label: const Text('Show event QR on screen'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isExportingQrPdf
                            ? null
                            : () {
                                final event = _events.firstWhere(
                                  (item) => item.id == _selectedEventId,
                                );
                                _exportEventQrPdf(event);
                              },
                        icon: _isExportingQrPdf
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.picture_as_pdf_rounded),
                        label: Text(
                          _isExportingQrPdf
                              ? 'Preparing QR PDF…'
                              : 'Download event QR PDF',
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    'Your events',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  if (_events.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('No events yet. Create your first event.'),
                      ),
                    ),
                  ..._events.map(
                    (event) => Card(
                      color: Colors.white,
                      child: ListTile(
                        onTap: () => _selectEvent(event.id),
                        title: Text(
                          event.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${event.category} · ${event.venue}\n'
                          '${event.registeredCount}/${event.capacity} registered',
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'View participants',
                              onPressed: () => _openParticipants(event),
                              icon: const Icon(Icons.people_alt_outlined),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (action) {
                                if (action == 'edit') _openEventForm(event);
                                if (action == 'delete') _deleteEvent(event);
                                if (action == 'qr_pdf') {
                                  _exportEventQrPdf(event);
                                }
                                if (action == 'show_qr') {
                                  _showEventQr(event);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'show_qr',
                                  child: Text('Show event QR on screen'),
                                ),
                                PopupMenuItem(
                                  value: 'qr_pdf',
                                  child: Text('Download event QR (PDF)'),
                                ),
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class EventQrDisplayPage extends StatelessWidget {
  const EventQrDisplayPage({super.key, required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(event.title)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: QrImageView(
                    data: eventQrCodeData(event.id!),
                    size: 280,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                event.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Attendees can scan this QR code to check in.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnalyticsCard extends StatelessWidget {
  const _AnalyticsCard({required this.analytics});

  final EventAnalytics? analytics;

  @override
  Widget build(BuildContext context) {
    final value = analytics;
    if (value == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text('Analytics are unavailable for this event.'),
        ),
      );
    }
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _Metric(label: 'Capacity', value: '${value.capacity}'),
            _Metric(label: 'Registered', value: '${value.registeredCount}'),
            _Metric(label: 'Checked in', value: '${value.checkedInCount}'),
            _Metric(label: 'Seats left', value: '${value.remainingSeats}'),
            _Metric(
              label: 'Peak check-in',
              value: value.peakCheckInHour ?? '—',
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
          ),
        ],
      ),
    );
  }
}

class _EventFormDialog extends StatefulWidget {
  const _EventFormDialog({required this.organizerId, this.event});

  final int organizerId;
  final EventModel? event;

  @override
  State<_EventFormDialog> createState() => _EventFormDialogState();
}

class _EventFormDialogState extends State<_EventFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _venue;
  late final TextEditingController _poster;
  late final TextEditingController _capacity;
  late String _category;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    _title = TextEditingController(text: event?.title);
    _description = TextEditingController(text: event?.description);
    _venue = TextEditingController(text: event?.venue);
    _poster = TextEditingController(text: event?.posterPath);
    _capacity = TextEditingController(text: '${event?.capacity ?? 100}');
    _category = event?.category ?? 'Technology';
    _date = event == null
        ? DateTime.now().add(const Duration(days: 14))
        : DateTime.parse(event.eventDate);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _venue.dispose();
    _poster.dispose();
    _capacity.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
    );
    if (time == null) return;
    setState(() {
      _date = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      EventModel(
        id: widget.event?.id,
        title: _title.text.trim(),
        description: _description.text.trim().isEmpty
            ? null
            : _description.text.trim(),
        category: _category,
        venue: _venue.text.trim(),
        eventDate: _date.toIso8601String(),
        posterPath: _poster.text.trim().isEmpty ? null : _poster.text.trim(),
        capacity: int.parse(_capacity.text),
        organizerId: widget.organizerId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.event == null ? 'Create event' : 'Edit event'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(_title, 'Title'),
                _field(
                  _description,
                  'Description',
                  required: false,
                  maxLines: 3,
                ),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    DropdownMenuItem(
                      value: 'Technology',
                      child: Text('Technology'),
                    ),
                    DropdownMenuItem(value: 'Arts', child: Text('Arts')),
                    DropdownMenuItem(
                      value: 'Wellness',
                      child: Text('Wellness'),
                    ),
                  ],
                  onChanged: (value) =>
                      setState(() => _category = value ?? 'Technology'),
                ),
                _field(_venue, 'Venue'),
                _field(_poster, 'Poster path or URL', required: false),
                _field(
                  _capacity,
                  'Capacity',
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final capacity = int.tryParse(value ?? '');
                    return capacity == null || capacity < 1
                        ? 'Enter a positive capacity'
                        : null;
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Date and time: ${_date.year}-'
                    '${_date.month.toString().padLeft(2, '0')}-'
                    '${_date.day.toString().padLeft(2, '0')} '
                    '${TimeOfDay.fromDateTime(_date).format(context)}',
                  ),
                  trailing: const Icon(Icons.calendar_month_rounded),
                  onTap: _pickDate,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = true,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label),
      validator:
          validator ??
          (value) => required && (value == null || value.trim().isEmpty)
              ? 'Enter $label'
              : null,
    );
  }
}

class OrganizerScannerPage extends StatefulWidget {
  const OrganizerScannerPage({super.key, required this.activeEventId});

  final int activeEventId;

  @override
  State<OrganizerScannerPage> createState() => _OrganizerScannerPageState();
}

class _OrganizerScannerPageState extends State<OrganizerScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _isProcessing = false;
  bool _cameraError = false;
  CheckInResult? _result;

  Future<void> _handleDetection(BarcodeCapture capture) async {
    if (_isProcessing || _result != null) return;
    final token = capture.barcodes
        .map((barcode) => barcode.rawValue)
        .whereType<String>()
        .where((value) => value.isNotEmpty)
        .firstOrNull;
    if (token == null) return;

    setState(() => _isProcessing = true);
    try {
      final result = await DatabaseHelper.instance.verifyAndCheckIn(
        token,
        widget.activeEventId,
      );
      if (!mounted) return;
      setState(() => _result = result);
      await _controller.stop();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _result = CheckInResult(
          success: false,
          message: 'Could not verify QR: $error',
        );
      });
      await _controller.stop();
    }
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
        title: const Text('Verify attendee QR'),
        actions: [
          IconButton(
            tooltip: 'Switch camera',
            onPressed: _controller.switchCamera,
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
          if (_cameraError)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Camera unavailable',
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      setState(() => _cameraError = false);
                      _controller.start();
                    },
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          if (_result == null && !_cameraError)
            const Center(
              child: Text(
                'Point the camera at an attendee pass',
                style: TextStyle(color: Colors.white),
              ),
            ),
          if (_isProcessing && _result == null)
            const Center(child: CircularProgressIndicator()),
          if (_result case final result?)
            Container(
              color: const Color(0xFF10131D).withValues(alpha: 0.94),
              padding: const EdgeInsets.all(28),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      result.success
                          ? Icons.check_circle_rounded
                          : Icons.error_rounded,
                      color: result.success
                          ? Colors.greenAccent
                          : Colors.redAccent,
                      size: 72,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      result.success
                          ? 'Checked in: ${result.attendeeName}'
                          : result.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
