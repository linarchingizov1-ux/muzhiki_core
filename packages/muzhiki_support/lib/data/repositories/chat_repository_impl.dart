import 'package:dio/dio.dart';
import 'package:muzhiki_dependencies/network/exception/network_exception.dart';
import 'package:muzhiki_dependencies/network/exception/network_map_error.dart';
import 'package:muzhiki_support/config/support_path.dart';
import 'package:muzhiki_support/data/models/my_chat.dart';
import 'package:muzhiki_support/data/models/socket/socket_connection.dart';
import 'package:muzhiki_support/domain/repositories/chat_repository.dart';
import 'package:talker/talker.dart';

class ChatRepositoryImpl implements ChatRepository {
  final Dio dio;
  const ChatRepositoryImpl(this.dio);
  @override
  Future<MyChatModel> getMyChats({required int page}) async {
    try {
      final response = await dio.get(
        SupportPath.myChat,
        queryParameters: {"page": page},
      );

      return MyChatModel.fromJson(response.data);
    } catch (e, st) {
      throw AppErrorMapper.I.map(e, st);
    }
  }

  @override
  Future getMyChannel() async {
    await dio.get(SupportPath.getMyChannel);
  }

  @override
  Future<int> createSession({required int channelId}) async {
    try {
      final response = await dio.post(
        SupportPath.createSession,
        data: {"channel_id": channelId, "app_type": "mp_master"},
      );

      return response.data['session_id'] as int;
    } catch (e, st) {
      throw AppErrorMapper.I.map(e, st);
    }
  }

  @override
  Future<SocketConnectionModel> getMessageChat({required int sessionId}) async {
    final history = await getChatHistory(sessionId: sessionId);
    return history.chat;
  }

  @override
  Future<({SocketConnectionModel chat, bool? hasMore})> getChatHistory({
    required int sessionId,
    String? before,
  }) async {
    try {
      final response = await dio.get(
        SupportPath.getMessageChat(sessionId: sessionId),
        queryParameters: before == null ? null : {'before': before},
      );
      final data = response.data as Map<String, dynamic>;
      return (
        chat: SocketConnectionModel.fromJson(data),
        hasMore: data['has_more'] as bool?,
      );
    } catch (e, st) {
      Talker().error(e, st);
      throw AppErrorMapper.I.map(e, st);
    }
  }

  @override
  Future<bool> reopenWebChat({required int sessionId}) async {
    try {
      final response = await dio.post(
        SupportPath.reopenWebChat,
        data: {"session_id": sessionId},
      );

      if (response.statusCode == 200 && response.data["success"] == true) {
        return true;
      } else {
        return false;
      }
    } catch (e, st) {
      throw AppErrorMapper.I.map(e, st);
    }
  }

  @override
  Future<bool> postScoreWebChat({
    required int sessionId,
    required int score,
  }) async {
    try {
      final data = {"session_id": sessionId, "score": score};
      final result = await dio.post(SupportPath.postScoreWebChat, data: data);
      if (result.statusCode == 200 && result.data['success'] == true) {
        return true;
      } else {
        return false;
      }
    } catch (e, st) {
      throw AppErrorMapper.I.map(e, st);
    }
  }

  @override
  Future<void> sendProblems({
    required AppException error,
    required String source,
  }) async {
    try {
      await dio.post(
        SupportPath.sendProblems,
        data: {
          "app": "master-app",
          "description": error.message,
          "source": source,
        },
      );
    } catch (e, st) {
      throw AppErrorMapper.I.map(e, st);
    }
  }
}
