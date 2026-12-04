import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:mcqanalysis/core/theme/SColor.dart';
import 'package:mcqanalysis/feature/study_room/services/study_room_api.dart';
import 'package:permission_handler/permission_handler.dart';

class StudyRoomSessionScreen extends StatefulWidget {
  final String roomId;
  const StudyRoomSessionScreen({super.key, required this.roomId});

  @override
  State<StudyRoomSessionScreen> createState() => _StudyRoomSessionScreenState();
}

class _StudyRoomSessionScreenState extends State<StudyRoomSessionScreen> {
  Room? _room;
  bool _micOn = false;
  String _status = 'Connecting…';
  final _messages = <Map<String, dynamic>>[];
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _connect();
  }

  Future<void> _connect() async {
    try {
      final join = await StudyRoomApi.instance.joinRoom(widget.roomId);
      final url = join['livekitUrl'] as String;
      final token = join['token'] as String;
      final room = Room();
      await room.connect(url, token);
      await room.localParticipant?.setMicrophoneEnabled(false);
      setState(() {
        _room = room;
        _status = 'Connected';
      });
      final history = await StudyRoomApi.instance.fetchMessages(widget.roomId);
      setState(() => _messages.addAll(history));
    } catch (e) {
      setState(() => _status = e.toString());
    }
  }

  Future<void> _toggleMic() async {
    final mic = await Permission.microphone.request();
    if (!mic.isGranted) {
      setState(() => _status = 'Microphone permission denied');
      return;
    }
    final room = _room;
    if (room == null) return;
    final next = !_micOn;
    await room.localParticipant?.setMicrophoneEnabled(next);
    setState(() => _micOn = next);
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final msg = await StudyRoomApi.instance.sendMessage(widget.roomId, text);
    setState(() {
      _messages.add(msg);
      _controller.clear();
    });
  }

  Future<void> _leave() async {
    await _room?.disconnect();
    await StudyRoomApi.instance.leaveRoom(widget.roomId);
    Get.back();
  }

  @override
  void dispose() {
    _room?.disconnect();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Study session'),
        backgroundColor: SColor.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: _leave, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(_status),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(_micOn ? Icons.mic : Icons.mic_off),
                onPressed: _toggleMic,
              ),
            ],
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                return ListTile(
                  title: Text('${m['senderName']}'),
                  subtitle: Text('${m['body']}'),
                );
              },
            ),
          ),
          SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(hintText: 'Message'),
                  ),
                ),
                IconButton(onPressed: _send, icon: const Icon(Icons.send)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
