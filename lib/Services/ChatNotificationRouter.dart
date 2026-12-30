import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Screens/AuthenticationScreen/Controller/AuthController.dart';
import 'package:mommilk_user/Screens/ChatListScreen/Controller/ChatController.dart';
import 'package:mommilk_user/Screens/ChatListScreen/Models/SessionModel.dart';
import 'package:mommilk_user/Screens/ChatScreen/ChatScreen.dart';
import 'package:mommilk_user/Screens/Dashboard/Controller/DashboardController.dart';
import 'package:mommilk_user/Utils/ApiService.dart';

/// The chat a notification points at, read from its `data` block.
///
/// Needs `sessionId` or `senderId`. `senderName`, `senderType` and
/// `recipientId` are used when the backend sends them.
class ChatTarget {
  final int? sessionId;
  final int? senderId;
  final int? recipientId;
  final String? senderName;
  final String? senderType;

  const ChatTarget({
    this.sessionId,
    this.senderId,
    this.recipientId,
    this.senderName,
    this.senderType,
  });

  /// Null when the data is not about a chat message.
  static ChatTarget? from(Map<String, dynamic> data) {
    String? text(List<String> keys) {
      for (final key in keys) {
        final value = data[key]?.toString().trim();
        if (value != null && value.isNotEmpty) return value;
      }
      return null;
    }

    int? number(List<String> keys) {
      final value = int.tryParse(text(keys) ?? '');
      return (value != null && value > 0) ? value : null;
    }

    final type = text(['type'])?.toLowerCase();
    final sessionId = number([
      'sessionId',
      'session_id',
      'chatId',
      'chat_id',
      'conversationId',
      'conversation_id',
    ]);
    final senderId = number(['senderId', 'sender_id']);

    final isChat = type == null
        ? sessionId != null
        : type.contains('chat') || type.contains('message');
    if (!isChat || (sessionId == null && senderId == null)) return null;

    return ChatTarget(
      sessionId: sessionId,
      senderId: senderId,
      recipientId: number([
        'recipientId',
        'recipient_id',
        'receiverId',
        'receiver_id',
      ]),
      senderName: text(['senderName', 'sender_name']),
      senderType: text(['senderType', 'sender_type']),
    );
  }
}

/// Opens the right conversation when a chat notification is tapped, whether the
/// app was in front, in the background or closed.
class ChatNotificationRouter {
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    // Must match default_notification_channel_id in AndroidManifest.xml.
    'default_notification_channel',
    'Messages',
    importance: Importance.high,
  );

  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static ChatTarget? _pending;
  static bool _opening = false;
  static final Set<String> _tapped = {};

  /// Android shows nothing for a push that arrives while the app is open, so
  /// those are shown with a local notification. iOS shows its own banner.
  static Future<void> initialize() async {
    if (!Platform.isAndroid) return;
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      onDidReceiveNotificationResponse: (response) =>
          _openPayload(response.payload),
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    // The app was closed with one of our own notifications still showing.
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      await _openPayload(launch!.notificationResponse?.payload);
    }
  }

  static Future<void> _openPayload(String? payload) async {
    if (payload == null) return;
    try {
      await handleTap(jsonDecode(payload) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Bad notification payload: $e');
    }
  }

  /// A notification was tapped. The chat opens now, or as soon as the home
  /// screen is up.
  static Future<void> handleTap(
    Map<String, dynamic> data, {
    String? messageId,
  }) async {
    if (messageId != null && !_tapped.add(messageId)) return;
    final target = ChatTarget.from(data);
    if (target == null) return;
    // Nobody is logged in, so the chat cannot belong to whoever logs in next.
    if (await ApiService.getAuthToken() == null) return;
    _pending = target;
    await consumePending();
  }

  /// Forget a tap that has not been opened yet (used on logout).
  static void clear() => _pending = null;

  /// Called when the home screen shows, and after every tap.
  static Future<void> consumePending() async {
    final target = _pending;
    if (target == null || _opening) return;
    // Not on the home screen yet: still starting, or an update screen is up.
    if (Get.key.currentState == null ||
        !Get.isRegistered<DashboardController>()) {
      return;
    }
    _pending = null;
    _opening = true;
    try {
      await _open(target);
    } catch (e) {
      debugPrint('Could not open chat from notification: $e');
      Fluttertoast.showToast(msg: 'Could not open this chat'.tr);
    } finally {
      _opening = false;
    }
    // Another notification was tapped while this one was loading.
    if (_pending != null) await consumePending();
  }

  static Future<void> _open(ChatTarget target) async {
    // Meant for another account that used this phone.
    if (target.recipientId != null && target.recipientId != user.id) return;

    final sessionId =
        target.sessionId ?? await _fetchSessionId(target.senderId!);
    var otherId = target.senderId == user.id ? null : target.senderId;
    var name = target.senderName;
    var userType = target.senderType;

    // Fill in whatever the notification did not carry.
    if (sessionId != null &&
        (otherId == null || name == null || userType == null)) {
      final other = (await _fetchSession(sessionId))?.otherUser;
      if (other != null) {
        otherId = other.id;
        name = other.name;
        userType = other.userType;
      }
    }

    // Without the other user's id, replies would have nowhere to go.
    if (sessionId == null || otherId == null) {
      Fluttertoast.showToast(msg: 'Could not open this chat'.tr);
      return;
    }

    final chat = Get.isRegistered<Chatcontroller>()
        ? Get.find<Chatcontroller>()
        : Get.put(Chatcontroller());
    chat.OpenChatUser(
      userID: otherId,
      session: sessionId,
      isDonar: userType != 'BUYER',
      userName: name ?? 'N/A'.tr,
    );
  }

  static Future<int?> _fetchSessionId(int userId) async {
    int? id;
    await ApiService.request(
      endpoint: '/chat/session/$userId',
      method: Api.GET,
      onSuccess: (response) => id = response.data['id'] as int?,
      onError: (_) {},
    );
    return id;
  }

  static Future<ChatSession?> _fetchSession(int sessionId) async {
    ChatSession? found;
    await ApiService.request(
      endpoint: '/chat/sessions?page=1&limit=100',
      method: Api.GET,
      onSuccess: (response) {
        for (final data in response.data['sessions']) {
          if (data['id'] == sessionId) {
            found = ChatSession.fromJson(data);
            break;
          }
        }
      },
      onError: (_) {},
    );
    return found;
  }

  /// A push arrived while the app is open. Returns false when it is not a chat
  /// message, so the caller can show it the usual way.
  static Future<bool> showForeground(RemoteMessage message) async {
    final target = ChatTarget.from(message.data);
    if (target == null) return false;

    // That conversation is already on screen.
    if (ChatScreen.openRoute != null && Get.isRegistered<Chatcontroller>()) {
      final chat = Get.find<Chatcontroller>();
      final sameChat = target.sessionId != null
          ? target.sessionId == chat.sessionID
          : target.senderId == chat.currentUser;
      if (sameChat) return true;
    }

    if (!Platform.isAndroid) return true;
    if (await ApiService.getAuthToken() == null) return true;

    await _local.show(
      // One notification per conversation; a newer message replaces it.
      id: target.sessionId ?? target.senderId!,
      title:
          message.notification?.title ??
          target.senderName ??
          'New message'.tr,
      body:
          message.notification?.body ??
          message.data['body']?.toString() ??
          'You have a new message'.tr,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          importance: Importance.high,
          priority: Priority.high,
          icon: 'ic_notification',
        ),
      ),
      payload: jsonEncode(message.data),
    );
    return true;
  }
}
