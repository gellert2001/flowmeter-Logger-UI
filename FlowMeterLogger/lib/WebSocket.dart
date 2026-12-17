import 'dart:async';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ngxlogger/SensorReading.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class SocketService extends ChangeNotifier {
  final TextEditingController ipcontroller = TextEditingController();
  final TextEditingController portcontroller = TextEditingController();
  WebSocketChannel? channel;
  StreamSubscription? subscription;
  String state = "not connected";
  bool isConnected = false;
  List<SensorReading> readData = [];

  SocketService( {
    this.channel,
    this.subscription,
    required this.state,
    required this.isConnected,
    required this.readData
  });

  // ignore: empty_constructor_bodies
  void connect() {
    //controller's ip needed
    final ip = ipcontroller.text.trim();
    final port = portcontroller.text.trim();
    if (ip.isEmpty) return;
    final url = 'ws://$ip:$port';
    notifyListeners();
    try {
      
      channel = WebSocketChannel.connect(Uri.parse(url));

      isConnected = true;
      state = "connected on $url";
      notifyListeners();
      subscription = channel!.stream.listen(
            (message) {
          final map = jsonDecode(message.toString()) as Map<String, dynamic>;
          final reading = SensorReading.fromJson(map);
          readData.insert(0, reading);
          if (readData.length > 20) readData.removeLast(); //if only 20 elements are in the list
          notifyListeners();
        },
        onDone: () {
          // NE írja felül a hibaüzenetet, ha már hiba volt!
          if (!state.startsWith("Hiba")) {
            state = "Disconnected ($url)";
          }
          isConnected = false;
          notifyListeners();
        },
        onError: (err) {
          state = "Hiba ($url): $err";
          isConnected = false;
          notifyListeners();
        },
      );
    } catch (e) {
      state = e.toString();
      notifyListeners();
    }
  }

  void disconnect() {
    isConnected = false;

    subscription?.cancel();
    channel?.sink.close();
    state = "not connected";
    notifyListeners();
  }

  @override
  void dispose() {
    subscription?.cancel();
    channel?.sink.close();
    ipcontroller.dispose();
    portcontroller.dispose();
    super.dispose();
  }
}
