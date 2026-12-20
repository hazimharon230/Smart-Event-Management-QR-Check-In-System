import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/event_model.dart';
import '../models/participant_detail.dart';
import '../services/participant_pdf_service.dart';

enum ParticipantSortOrder {
  nameAscending,
  nameDescending,
  newestFirst,
  oldestFirst,
  checkedInFirst,
  registeredFirst,
}

extension ParticipantSortOrderLabel on ParticipantSortOrder {
  String get label => switch (this) {
    ParticipantSortOrder.nameAscending => 'Name (A-Z)',
    ParticipantSortOrder.nameDescending => 'Name (Z-A)',
    ParticipantSortOrder.newestFirst => 'Registration Date (Newest First)',
    ParticipantSortOrder.oldestFirst => 'Registration Date (Oldest First)',
    ParticipantSortOrder.checkedInFirst => 'Status (Checked-In First)',
    ParticipantSortOrder.registeredFirst => 'Status (Registered First)',
  };
}

class EventParticipantsPage extends StatefulWidget {
  const EventParticipantsPage({super.key, required this.event});

  final EventModel event;

  @override
  State<EventParticipantsPage> createState() => _EventParticipantsPageState();
}

class _EventParticipantsPageState extends State<EventParticipantsPage> {
  List<ParticipantDetail> _participants = [];
  ParticipantSortOrder _sortOrder = ParticipantSortOrder.newestFirst;
  bool _isLoading = true;
  bool _isExporting = false;
  String? _loadError;

  int get _checkedInCount =>
      _participants.where((participant) => participant.status == 'checked_in').length;

  List<ParticipantDetail> get _sortedParticipants {
    final sorted = List<ParticipantDetail>.of(_participants);
    switch (_sortOrder) {
      case ParticipantSortOrder.nameAscending:
        sorted.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case ParticipantSortOrder.nameDescending:
        sorted.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
      case ParticipantSortOrder.newestFirst:
        sorted.sort(
          (a, b) => _timestamp(b.registeredAt).compareTo(
            _timestamp(a.registeredAt),
          ),
        );
      case ParticipantSortOrder.oldestFirst:
        sorted.sort(
          (a, b) => _timestamp(a.registeredAt).compareTo(
            _timestamp(b.registeredAt),
          ),
        );
      case ParticipantSortOrder.checkedInFirst:
        sorted.sort(
          (a, b) => _statusRank(a).compareTo(_statusRank(b)),
        );
      case ParticipantSortOrder.registeredFirst:
        sorted.sort(
          (a, b) => _statusRank(b).compareTo(_statusRank(a)),
        );
    }
    return sorted;
  }

  @override
  void initState() {
    super.initState();
    _loadParticipants();
  }

  Future<void> _loadParticipants() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final participants = await DatabaseHelper.instance.getEventParticipants(
        widget.event.id!,
      );
      if (!mounted) return;
      setState(() {
        _participants = participants;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Could not load participants: $error';
      });
    }
  }

  Future<void> _exportPdf() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      await ParticipantPdfService.shareParticipants(
        event: widget.event,
        participants: _sortedParticipants,
        checkedInCount: _checkedInCount,
        sortOrder: _sortOrder.label,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not export participants PDF: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event participants'),
        actions: [
          TextButton.icon(
            onPressed: _isLoading || _isExporting ? null : _exportPdf,
            icon: _isExporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_rounded),
            label: Text(_isExporting ? 'Preparing…' : 'Export PDF'),
          ),
        ],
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
                      onPressed: _loadParticipants,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadParticipants,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  _EventSummaryCard(
                    event: widget.event,
                    totalJoined: _participants.length,
                    checkedInCount: _checkedInCount,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<ParticipantSortOrder>(
                    initialValue: _sortOrder,
                    decoration: const InputDecoration(
                      labelText: 'Sort participants',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                    items: ParticipantSortOrder.values
                        .map(
                          (order) => DropdownMenuItem(
                            value: order,
                            child: Text(
                              order.label,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (order) {
                      if (order != null) setState(() => _sortOrder = order);
                    },
                  ),
                  const SizedBox(height: 12),
                  if (_participants.isEmpty)
                    const Card(
                      color: Colors.white,
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Icon(Icons.people_outline_rounded, size: 36),
                            SizedBox(height: 8),
                            Text(
                              'Nobody has joined this event yet.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._sortedParticipants.map(
                      (participant) => _ParticipantCard(
                        participant: participant,
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _EventSummaryCard extends StatelessWidget {
  const _EventSummaryCard({
    required this.event,
    required this.totalJoined,
    required this.checkedInCount,
  });

  final EventModel event;
  final int totalJoined;
  final int checkedInCount;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              event.title,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text('${_formatTimestamp(event.eventDate)} · ${event.venue}'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 20,
              runSpacing: 8,
              children: [
                _SummaryMetric(
                  label: 'Total joined',
                  value: '$totalJoined / ${event.capacity}',
                ),
                _SummaryMetric(
                  label: 'Checked in',
                  value: '$checkedInCount',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _ParticipantCard extends StatelessWidget {
  const _ParticipantCard({required this.participant});

  final ParticipantDetail participant;

  @override
  Widget build(BuildContext context) {
    final isCheckedIn = participant.status == 'checked_in';
    final statusColor = isCheckedIn
        ? const Color(0xFF20845A)
        : Theme.of(context).colorScheme.primary;
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        participant.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(participant.email),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Text(
                      isCheckedIn ? 'Checked in' : 'Registered',
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Registered: ${_formatTimestamp(participant.registeredAt)}'),
            if (isCheckedIn)
              Text(
                'Checked in: ${participant.checkedInAt == null ? '—' : _formatTimestamp(participant.checkedInAt!)}',
              ),
          ],
        ),
      ),
    );
  }
}

int _statusRank(ParticipantDetail participant) =>
    participant.status == 'checked_in' ? 0 : 1;

DateTime _timestamp(String value) =>
    DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);

String _formatTimestamp(String value) {
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return value;
  final local = parsed.toLocal();
  final date =
      '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
  final time =
      '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
  return '$date $time';
}
