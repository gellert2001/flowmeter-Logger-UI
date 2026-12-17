import 'package:flutter/material.dart';
import 'package:ngxlogger/SensorReading.dart';
import 'package:ngxlogger/WebSocket.dart';
import 'SensortChart.dart';

class WebsocketScreen extends StatefulWidget {
  const WebsocketScreen({super.key});

  @override
  State<WebsocketScreen> createState() => _WebsocketScreenState();
}

class _WebsocketScreenState extends State<WebsocketScreen> {
  // Létrehozzuk a WebSocket kezelőt
  List<SensorReading> data = [];
  late final SocketService socketService = SocketService(
    state: "not connected",
    isConnected: false,
    readData: data,
  );

  @override
  void dispose() {
    socketService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A ListenableBuilder automatikusan újrarajzolja a képernyőt és a grafikont,
    // valahányszor a socketService meghívja a notifyListeners()-t!
    return ListenableBuilder(
      listenable: socketService,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('NGX DATALOGGER APP')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: socketService.ipcontroller,
                        decoration: const InputDecoration(
                          labelText: "PICO's ip address",
                          hintText: "10.0.2.2",
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: socketService.portcontroller,
                        decoration: const InputDecoration(
                          labelText: "Port",
                          hintText: "8765",
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    Expanded(
                      flex:1,
                      child: Text(
                        socketService.readData.isNotEmpty
                            ? '${socketService.readData.last.value} °C\n'
                            : 'Nincs adat',
                      )
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: socketService.isConnected
                          ? socketService.disconnect
                          : socketService.connect,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: socketService.isConnected ? Colors.red : Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(socketService.isConnected ? 'disconnect' : 'connect'),

                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Állapot: ${socketService.state}'),
                ),
                const SizedBox(height: 20),

                // Itt adod át a WebSocket objektumot a SensorChart-nak!
                SensorChart(socket: socketService),
              ],
            ),
          ),
        );
      },
    );
  }
}