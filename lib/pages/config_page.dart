import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class ConfigPage extends StatefulWidget {
  final VoidCallback onLogout;

  const ConfigPage({super.key, required this.onLogout});

  @override
  State<ConfigPage> createState() => _ConfigPageState();
}

class _ConfigPageState extends State<ConfigPage> {
  bool notificacionesActivadas = true;
  double intervalo = 1;
  Timer? temporizador;

  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  @override
  void initState() {
    super.initState();

    // Configuración del plugin
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // Si ya está activado al inicio, empieza
    if (notificacionesActivadas) {
      iniciarTemporizador();
    }
  }

  // 🔔 Función para mostrar la notificación
  Future<void> mostrarNotificacion() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'canal_id',
      'Canal Notificaciones',
      channelDescription: 'Este canal es para notificaciones locales',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails detalles = NotificationDetails(
      android: androidDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      0,
      '¡Hidratación!',
      'Es hora de tomar agua 💧',
      detalles,
    );
  }

  // ⏳ Inicia el temporizador para repetir la notificación
  void iniciarTemporizador() {
    detenerTemporizador(); // Para evitar duplicados

    temporizador = Timer.periodic(
      Duration(minutes: intervalo.toInt()),
      (timer) => mostrarNotificacion(),
    );
  }

  // ⏹ Detiene el temporizador
  void detenerTemporizador() {
    temporizador?.cancel();
    temporizador = null;
  }

  @override
  void dispose() {
    detenerTemporizador();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDAF0FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: Image.asset(
                      'assets/logo.png',
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Configuración',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Notificaciones',
                    style: TextStyle(fontSize: 18),
                  ),
                  Switch(
                    value: notificacionesActivadas,
                    onChanged: (valor) {
                      setState(() {
                        notificacionesActivadas = valor;
                      });

                      if (valor) {
                        mostrarNotificacion(); // Una al momento de activar
                        iniciarTemporizador();
                      } else {
                        detenerTemporizador();
                      }
                    },
                  ),
                ],
              ),

              const SizedBox(height: 30),

              const Text(
                'Intervalo entre recordatorios (minutos)',
                style: TextStyle(fontSize: 18),
              ),
              Slider(
                value: intervalo,
                min: 1,
                max: 60,
                divisions: 59,
                label: '${intervalo.toInt()} min',
                onChanged: (valor) {
                  setState(() {
                    intervalo = valor;
                  });

                  if (notificacionesActivadas) {
                    iniciarTemporizador(); // Reinicia con nuevo intervalo
                  }
                },
              ),
              Center(
                child: Text(
                  'Cada ${intervalo.toInt()} minutos',
                  style: const TextStyle(fontSize: 16),
                ),
              ),

              const Spacer(),

              Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text("Cerrar sesión"),
                        content: const Text("¿Estás seguro de que deseas cerrar sesión?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("Cancelar"),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              widget.onLogout();
                            },
                            child: const Text("Salir"),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text("Cerrar sesión"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
