import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:mommilk_user/Screens/AuthenticationScreen/Controller/AuthController.dart';

import 'package:mommilk_user/Screens/ChatListScreen/Models/ChatModel.dart';
import 'package:mommilk_user/Screens/ChatListScreen/Models/SessionModel.dart';
import 'package:mommilk_user/Screens/ChatScreen/ChatScreen.dart';

import 'package:mommilk_user/Utils/ApiService.dart';
import 'package:socket_io_client/socket_io_client.dart';

// 1. Add WidgetsBindingObserver mixin
class Chatcontroller extends GetxController with WidgetsBindingObserver {
  late Socket socket;

  int unReadMessage = 0;
  int currentUser = 0;
  String currentUserName = "";
  int sessionID = 0;
  bool isDonar = false;

  ScrollController scrollController = ScrollController();
  TextEditingController messageText = TextEditingController();
  List<ChatMessage> messageList = [];
  List<ChatSession> chatSessionList = [];

  // If you have AuthController with user model:
  // final authController = Get.find<AuthController>();
  // UserModel get user => authController.user;
  // MOCK USER FOR CONTEXT (Replace with your actual User getter)

  @override
  void onInit() {
    super.onInit();
   
    WidgetsBinding.instance.addObserver(this);

    startWebsocketConnection();
    loadAllSessions();
  }

  @override
  void onClose() {
    // 3. Remove the observer to prevent memory leaks
    WidgetsBinding.instance.removeObserver(this);

    try {
      socket.disconnect();
      socket.dispose(); // Use dispose instead of close for cleaner cleanup
    } catch (e) {
      log("Error closing socket: $e");
    }

    messageText.dispose();
    super.onClose();
  }

  // 4. Handle App Lifecycle Changes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    log('App Lifecycle State: $state', name: 'ChatController');

    if (state == AppLifecycleState.resumed) {
      // App is back in the foreground
      _handleAppResumed();
    }
  }

  /// Logic to run when app returns to foreground
  void _handleAppResumed() {
    // Check if socket is disconnected and reconnect
    if (socket.disconnected) {
      log(
        '🔄 App resumed: Socket disconnected, attempting reconnect...',
        name: 'ChatController',
      );
      socket.connect();
    } else {
      log(
        '✅ App resumed: Socket is already connected.',
        name: 'ChatController',
      );
    }

    // CRITICAL: Refresh data because we might have missed events while in background
    loadAllSessions();
    // Only refresh while a chat is open: sessionID is 0 before the first chat
    // and -1 after ChatScreen is closed.
    if (sessionID > 0) {
      loadUserFullMessage(sID: sessionID);
    }
  }

  Future<void> startWebsocketConnection() async {
    String authToken = await ApiService.getAuthToken() ?? "";

    // Added reconnection options for better stability
    socket = io(
      /// please not here change the url to staging or production accordingly
      "wss://${ApiService.baseUrl.replaceAll("https://", "")}/chat",

      OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': authToken})
          .enableAutoConnect()
          .setReconnectionDelay(1000) // Retry every 1 second initially
          .setReconnectionAttempts(double.infinity) // Keep retrying
          .build(),
    );

    socket.onConnect((_) {
      log('✅ Connected to chat socket', name: 'ChatController');

      // Receipts and messages sent while disconnected are not replayed here.
      loadAllSessions();
      _refreshOpenChat();
    });

    socket.onDisconnect((reason) {
      log('❌ Disconnected from chat socket: $reason', name: 'ChatController');
      // If disconnected due to network issues, the AutoConnect options handle it.
      // If disconnected due to backgrounding, didChangeAppLifecycleState handles it.
    });

    socket.onConnectError((data) {
      log('⚠️ Connect Error: $data', name: 'ChatController');
    });

    socket.onError((data) {
      log('⚠️ Socket error: $data', name: 'ChatController');
    });

    // --- Event Listeners ---
    socket.on('messagesRead', (data) {
      final map = Map<String, dynamic>.from(data);
      if (map['messageIds'] != null) {
        final ids = List<int>.from(map['messageIds']);
        for (var id in ids) {
          updateReadStatus(id);
        }
      }
    });

    socket.on('messagesDelivered', (data) {
      // The payload is not confirmed yet, so no field is read from it: the
      // open chat is reloaded and its isDelivered values come from the server.
      log('messagesDelivered -- > $data', name: 'ChatController');
      _refreshOpenChat();
    });

    socket.on('newMessageSent', (data) {
      log("new Message sent -- > {${data}}");
      final message = ChatMessage.fromJson(Map<String, dynamic>.from(data));

      if (_addMessage(message)) {
        _scrollToBottom();
      }
      update();
      if (data["session"] != null) {
        final session = ChatSession.fromJson(
          Map<String, dynamic>.from(data["session"]),
        );
        updateSessionLastMessages(session);
      }
    });

    socket.on('newMessage', (data) {
      log("new Message get -- > {${data}}");
      final message = ChatMessage.fromJson(Map<String, dynamic>.from(data));

      _markDelivered([message]);

      if (_addMessage(message)) {
        if (message.senderId != user.id) {
          _scrollToBottom();
        }
        update();
        markAllAsRead();
      }

      if (data["session"] != null) {
        final session = ChatSession.fromJson(
          Map<String, dynamic>.from(data["session"]),
        );
        updateSessionLastMessages(session);
      }
    });
  }

  /// Adds a live message to the open chat. False if it belongs to another chat
  /// or is already listed.
  bool _addMessage(ChatMessage message) {
    if (message.sessionId != sessionID ||
        messageList.any((m) => m.id == message.id)) {
      return false;
    }
    messageList.add(message);
    return true;
  }

  /// Tells the sender that these incoming messages reached this phone.
  void _markDelivered(Iterable<ChatMessage> messages) {
    final ids = [
      for (final m in messages)
        if (m.senderId != user.id && !m.isDelivered) m.id,
    ];
    if (ids.isNotEmpty) {
      socket.emit('markAsDelivered', {'messageIds': ids});
    }
  }

  /// True only while the open conversation can actually be seen.
  bool get _chatVisible {
    final state = WidgetsBinding.instance.lifecycleState;
    return sessionID > 0 &&
        (ChatScreen.openRoute?.isCurrent ?? false) &&
        (state == null || state == AppLifecycleState.resumed);
  }

  void _refreshOpenChat() {
    if (sessionID > 0) {
      loadUserFullMessage(sID: sessionID, quiet: true);
    }
  }

  void _scrollToBottom() {
    if (scrollController.hasClients) {
      // Small delay ensures the list has rendered the new item
      Future.delayed(Duration(milliseconds: 100), () {
        scrollController.animateTo(
          0.0, // Assuming reverse: true in ListView, otherwise use maxScrollExtent
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  void updateUnreadMessage() {
    unReadMessage = 0;
    for (var session in chatSessionList) {
      unReadMessage += session.unreadCount;
    }
    update();
  }

  void countUnreadMessage() {
    updateUnreadMessage();
  }

  void updateSessionLastMessages(ChatSession session) {
    final index = chatSessionList.indexWhere((s) => s.id == session.id);
    if (index != -1) {
      chatSessionList.removeAt(index);
    }
    // The server may have counted before hearing that these were read.
    if (session.id == sessionID && _chatVisible) {
      session.unreadCount = 0;
    }
    chatSessionList.insert(0, session);
    updateUnreadMessage();
  }

  void markAllAsRead() {
    // Never while the app is in the background or the chat is not on screen.
    if (!_chatVisible || messageList.isEmpty) return;

    final List<int> messageIds = [];

    for (var msg in messageList) {
      if (msg.sessionId == sessionID && !msg.isRead && msg.senderId != user.id) {
        msg.isRead = true;
        messageIds.add(msg.id);
      }
    }

    final sessionIndex = chatSessionList.indexWhere((s) => s.id == sessionID);
    if (sessionIndex != -1) {
      chatSessionList[sessionIndex].unreadCount = 0;
    }

    updateUnreadMessage();

    if (messageIds.isNotEmpty) {
      socket.emit('markAsRead', {'messageIds': messageIds});
    } else {
      update();
    }
  }

  void updateReadStatus(int id) {
    for (var msg in messageList) {
      if (msg.id == id) {
        msg.isRead = true;
        break;
      }
    }
    for (var session in chatSessionList) {
      if (session.lastMessage?.id == id) {
        session.lastMessage!.isRead = true;
        // A receipt for my own message does not change what I have to read.
        if (session.lastMessage!.senderId != user.id &&
            session.unreadCount > 0) {
          session.unreadCount -= 1;
        }
        break;
      }
    }
    updateUnreadMessage();
  }

  void sentMessage(String message) {
    log("send message function ->" + currentUser.toString());
    socket.emit('sendMessage', {
      'recipientId': currentUser,
      'content': message,
    });
  }

 void OpenChatUser({
  required int userID,
  int session = 0,
  required bool isDonar,
  required userName,
}) {
  // Don't carry one person's messages or half-typed reply over to another.
  if (userID != currentUser) {
    messageList.clear();
    messageText.clear();
  }
  currentUser = userID;
  currentUserName = userName;
  this.isDonar = isDonar;

  if (session != 0) {
    sessionID = session;

    loadUserFullMessage(sID: sessionID);

    _showChatScreen();
  } else {
    ApiService.request(
      endpoint: "/chat/session/$userID",
      method: Api.GET,
      onSuccess: (dataResponse) {
        sessionID = dataResponse.data["id"];

        loadUserFullMessage(sID: sessionID);

        _showChatScreen();
      },
      onError: (error) {},
    );
  }
}

  /// Only one chat screen can exist, because they all share this controller.
  /// If one is already open, go back to it and let it show the new chat.
  void _showChatScreen() {
    final route = ChatScreen.openRoute;
    if (route != null && route.isActive) {
      Get.until((r) => r == route);
      update();
    } else {
      Get.to(() => ChatScreen(), transition: Transition.rightToLeft);
    }
  }

  /// [quiet] is for background refreshes: no scrolling and no error toast.
  void loadUserFullMessage({required int sID, bool quiet = false}) {
    ApiService.request(
      endpoint: "/chat/sessions/$sID/messages",
      method: Api.GET,
      onSuccess: (dataResponse) {
        // The user has moved to another chat since this was requested.
        if (sID != sessionID) return;
        _mergeHistory([
          for (var data in dataResponse.data["messages"])
            ChatMessage.fromJson(data),
        ]);

        update();
        _markDelivered(messageList);
        markAllAsRead();
        if (!quiet) _scrollToBottom();
      },
      onError: (error) {
        if (!quiet) Fluttertoast.showToast(msg: 'Could not load messages'.tr);
      },
    );
  }

  /// Replaces the list with the server's history without losing a message that
  /// arrived during the request, or turning a read one back into unread.
  void _mergeHistory(List<ChatMessage> history) {
    final current = {
      for (final m in messageList)
        if (m.sessionId == sessionID) m.id: m,
    };
    for (final message in history) {
      if (current.remove(message.id)?.isRead ?? false) {
        message.isRead = true;
      }
    }
    messageList
      ..clear()
      ..addAll(history)
      ..addAll(current.values);
  }

  void loadAllSessions() {
    ApiService.request(
      endpoint: "/chat/sessions?page=1&limit=100",
      method: Api.GET,
      onSuccess: (dataResponse) {
        chatSessionList.clear();
        for (var data in dataResponse.data["sessions"]) {
          final session = ChatSession.fromJson(data);
          if (session.id == sessionID && _chatVisible) {
            session.unreadCount = 0;
          }
          chatSessionList.add(session);
        }
        // Messages that arrived while the app was closed are delivered now.
        _markDelivered([
          for (final session in chatSessionList)
            if (session.lastMessage != null) session.lastMessage!,
        ]);
        updateUnreadMessage();
      },
      onError: (error) {},
    );
  }

  void loadSessionData(int userID) {
    ApiService.request(
      endpoint: "/chat/session/$userID",
      method: Api.GET,
      onSuccess: (dataResponse) {
        final int sID = dataResponse.data["id"];
        sessionID = sID;
        loadUserFullMessage(sID: sID);
      },
      onError: (error) {},
    );
  }
}
