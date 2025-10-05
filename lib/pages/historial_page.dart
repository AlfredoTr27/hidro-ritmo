import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class HistorialPage extends StatefulWidget {
  final int userId;

  const HistorialPage({super.key, required this.userId});

  @override
  State<HistorialPage> createState() => _HistorialPageState();
}

class _HistorialPageState extends State<HistorialPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Map<String, dynamic>> _logs = [];

  @override
  void initState() {
    super.initState();
    // Inicializa datos de formato en español y luego carga historial
    initializeDateFormatting('es_ES', null).then((_) {
      _cargarHistorial();
    });
  }

  Future<void> _cargarHistorial() async {
    final logs = await _dbHelper.getWaterLogs(widget.userId);

    // Mapa temporal: clave = fecha (solo día) en ISO, valor = suma de amount
    final Map<String, int> acumuladosPorDia = {};

    // Convierte varios formatos de 'date' a DateTime truncado (sin hora)
    DateTime _toDateOnly(dynamic value) {
      if (value is DateTime) {
        return DateTime(value.year, value.month, value.day);
      }
      if (value is int) {
        // Detecta si es seconds (pequeño) o milliseconds (grande)
        int millis = value;
        if (millis.abs() < 1000000000000) {
          // probable seconds -> convertir a ms
          millis = millis * 1000;
        }
        final d = DateTime.fromMillisecondsSinceEpoch(millis);
        return DateTime(d.year, d.month, d.day);
      }
      if (value is double) {
        int millis = value.toInt();
        if (millis.abs() < 1000000000000) millis = millis * 1000;
        final d = DateTime.fromMillisecondsSinceEpoch(millis);
        return DateTime(d.year, d.month, d.day);
      }
      if (value is String) {
        DateTime? parsed = DateTime.tryParse(value);
        // Intentar convertir espacios a 'T' si no tiene la T
        if (parsed == null && value.contains(' ')) {
          parsed = DateTime.tryParse(value.replaceFirst(' ', 'T'));
        }
        // Si aún no se pudo, intentar parsear como número (epoch)
        if (parsed == null) {
          final numVal = int.tryParse(value);
          if (numVal != null) {
            int millis = numVal;
            if (millis.abs() < 1000000000000) millis = millis * 1000;
            final d = DateTime.fromMillisecondsSinceEpoch(millis);
            return DateTime(d.year, d.month, d.day);
          }
        }
        parsed ??= DateTime.now(); // fallback seguro
        return DateTime(parsed.year, parsed.month, parsed.day);
      }
      // fallback general
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day);
    }

    // Convierte cualquier cosa a int (si viene como String lo parsea)
    int _toInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is double) return v.toInt();
      final s = v.toString();
      return int.tryParse(s) ?? (double.tryParse(s)?.toInt() ?? 0);
    }

    for (var log in logs) {
      final fechaSinHora = _toDateOnly(log['date']);
      final clave = fechaSinHora.toIso8601String();
      final amount = _toInt(log['amount']);

      acumuladosPorDia[clave] = (acumuladosPorDia[clave] ?? 0) + amount;
    }

    // Convertir el mapa en la lista que usa el ListView
    final listaAgrupada = acumuladosPorDia.entries
        .map((e) => {'date': e.key, 'amount': e.value})
        .toList();

    // Comparador robusto: acepta String ISO, DateTime o epoch
    DateTime _dynamicToDate(dynamic d) {
      if (d is DateTime) return DateTime(d.year, d.month, d.day);
      if (d is String) {
        final parsed = DateTime.tryParse(d);
        if (parsed != null) return DateTime(parsed.year, parsed.month, parsed.day);
        // si viene como número dentro de string
        final n = int.tryParse(d);
        if (n != null) {
          int millis = n;
          if (millis.abs() < 1000000000000) millis = millis * 1000;
          final dt = DateTime.fromMillisecondsSinceEpoch(millis);
          return DateTime(dt.year, dt.month, dt.day);
        }
      }
      if (d is int) {
        int millis = d;
        if (millis.abs() < 1000000000000) millis = millis * 1000;
        final dt = DateTime.fromMillisecondsSinceEpoch(millis);
        return DateTime(dt.year, dt.month, dt.day);
      }
      // fallback
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day);
    }

    // Ordenar por fecha descendente (más reciente primero)
    listaAgrupada.sort(
        (a, b) => _dynamicToDate(b['date']).compareTo(_dynamicToDate(a['date'])));

    setState(() {
      _logs = listaAgrupada;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDAF0FF),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                ClipOval(
                  child: Image.asset(
                    'assets/logo.png',
                    height: 100,
                    width: 100,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 20),
                const Expanded(
                  child: Text(
                    'Historial',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              'Últimos registros',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.lightBlue[100],
                borderRadius: BorderRadius.circular(16),
              ),
              child: _logs.isEmpty
                  ? const Center(child: Text("No hay registros todavía"))
                  : ListView.builder(
                      itemCount: _logs.length,
                      itemBuilder: (context, index) {
                        final log = _logs[index];
                        final fecha = DateFormat("EEEE d 'de' MMMM", 'es_ES')
                            .format(DateTime.parse(log['date']));
                        return ListTile(
                          leading:
                              const Icon(Icons.water_drop, color: Colors.blue),
                          title: Text(fecha),
                          trailing: Text("${log['amount']} ml"),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
