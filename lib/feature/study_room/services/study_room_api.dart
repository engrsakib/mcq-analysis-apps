import 'package:dio/dio.dart';
import 'package:mcqanalysis/core/network/dio_client.dart';

class StudyRoomApi {
  StudyRoomApi._();
  static final StudyRoomApi instance = StudyRoomApi._();

  Dio get _dio => DioClient.instance.dio;

  Future<List<Map<String, dynamic>>> fetchRooms() async {
    final res = await _dio.get('study-room');
    final data = res.data;
    if (data is Map && data['success'] == true) {
      return List<Map<String, dynamic>>.from(data['data'] as List);
    }
    throw Exception(data is Map ? '${data['message']}' : 'Failed to load rooms');
  }

  Future<Map<String, dynamic>> joinRoom(String id) async {
    final res = await _dio.post('study-room/$id/join');
    final data = res.data;
    if (data is Map && data['success'] == true) {
      return Map<String, dynamic>.from(data['data'] as Map);
    }
    throw Exception(data is Map ? '${data['message']}' : 'Join failed');
  }

  Future<void> leaveRoom(String id) async {
    await _dio.post('study-room/$id/leave');
  }

  Future<List<Map<String, dynamic>>> fetchMessages(String id) async {
    final res = await _dio.get('study-room/$id/messages');
    final data = res.data;
    if (data is Map && data['success'] == true) {
      return List<Map<String, dynamic>>.from(data['data'] as List);
    }
    return [];
  }

  Future<Map<String, dynamic>> sendMessage(String id, String body) async {
    final res = await _dio.post(
      'study-room/$id/messages',
      data: {'body': body},
    );
    final data = res.data;
    if (data is Map && data['success'] == true) {
      return Map<String, dynamic>.from(data['data'] as Map);
    }
    throw Exception('Send failed');
  }
}
