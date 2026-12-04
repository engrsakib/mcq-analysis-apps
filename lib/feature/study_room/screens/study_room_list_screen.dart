import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mcqanalysis/core/theme/SColor.dart';
import 'package:mcqanalysis/feature/study_room/screens/study_room_session_screen.dart';
import 'package:mcqanalysis/feature/study_room/services/study_room_api.dart';

class StudyRoomListScreen extends StatefulWidget {
  const StudyRoomListScreen({super.key});

  @override
  State<StudyRoomListScreen> createState() => _StudyRoomListScreenState();
}

class _StudyRoomListScreenState extends State<StudyRoomListScreen> {
  List<Map<String, dynamic>> _rooms = [];
  bool _loading = true;
  String? _error;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _load();
    _pollTimer = Timer.periodic(const Duration(seconds: 30), (_) => _load());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rooms = await StudyRoomApi.instance.fetchRooms();
      setState(() => _rooms = rooms);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final active =
        _rooms.where((r) => r['status'] == 'active').toList(growable: false);
    final upcoming =
        _rooms.where((r) => r['status'] == 'scheduled').toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Room'),
        backgroundColor: SColor.primary,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Learn together. Discuss together.',
              style: TextStyle(fontSize: 14),
            ),
            if (_loading) const LinearProgressIndicator(),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            _section('Active rooms', active),
            _section('Upcoming rooms', upcoming),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Map<String, dynamic>> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('None right now.'),
          ),
        ...items.map(_roomTile),
      ],
    );
  }

  Widget _roomTile(Map<String, dynamic> room) {
    final count = room['participantCount'] ?? 0;
    final max = room['maxParticipants'] ?? 0;
    final full = count >= max;
    final active = room['status'] == 'active';

    return Card(
      child: ListTile(
        title: Text('${room['title']}'),
        subtitle: Text(
          '${room['topic'] ?? ''}\n$count / $max participants',
        ),
        isThreeLine: true,
        trailing: active
            ? (full
                ? const Text('Full', style: TextStyle(color: Colors.red))
                : ElevatedButton(
                    onPressed: () => Get.to(
                      () => StudyRoomSessionScreen(roomId: '${room['id']}'),
                    ),
                    child: const Text('Join'),
                  ))
            : Text('${room['status']}'),
      ),
    );
  }
}
