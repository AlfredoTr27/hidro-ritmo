import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'database_helper.dart';

class MetaDiariaPage extends StatefulWidget {
  final int meta;
  final int userId;
  final Function(int) onAgregar;

  const MetaDiariaPage({
    super.key,
    required this.meta,
    required this.userId,
    required this.onAgregar,
  });

  @override
  State<MetaDiariaPage> createState() => _MetaDiariaPageState();
}

class _MetaDiariaPageState extends State<MetaDiariaPage> {
  final TextEditingController _controller = TextEditingController();
  int _tomadoActual = 0;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarProgreso();
  }

  Future<void> _cargarProgreso() async {
    final db = DatabaseHelper.instance;
    final hoy = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final registros = await db.getWaterLogs(widget.userId);
    final logHoy = registros.firstWhere(
      (log) => log['date'] == hoy,
      orElse: () => {},
    );

    if (logHoy.isNotEmpty) {
      setState(() {
        _tomadoActual = logHoy['amount'] ?? 0;
      });
    }

    setState(() {
      _cargando = false;
    });
  }

  Future<void> _registrar() async {
    final cantidad = int.tryParse(_controller.text);
    if (cantidad == null || cantidad <= 0) return;

    if (_tomadoActual + cantidad > widget.meta) {
      final excedente = (_tomadoActual + cantidad) - widget.meta;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No puedes registrar $cantidad ml porque excede la meta diaria en $excedente ml.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _tomadoActual += cantidad;
    });

    final db = DatabaseHelper.instance;
    final hoy = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final registros = await db.getWaterLogs(widget.userId);
    final logHoy = registros.firstWhere(
      (log) => log['date'] == hoy,
      orElse: () => {},
    );

    if (logHoy.isNotEmpty) {
      await db.updateWaterLog(logHoy['id'], _tomadoActual);
    } else {
      await db.insertWaterLog(widget.userId, hoy, _tomadoActual);
    }

    widget.onAgregar(cantidad);

    _controller.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$cantidad ml registrados correctamente')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    final progreso = (_tomadoActual / widget.meta).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFFDAF0FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/logo.png',
                        height: 180,
                        width: 180,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Meta Diaria',
                            style: TextStyle(
                                fontSize: 26, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text('${widget.meta} ml',
                              style: const TextStyle(fontSize: 18)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              LinearProgressIndicator(
                value: progreso,
                minHeight: 20,
                backgroundColor: Colors.grey[300],
                color: progreso >= 1 ? Colors.green : Colors.blue,
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                color: const Color(0xFF5FA3D2),
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Agua que vas tomando: $_tomadoActual / ${widget.meta} ml',
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                margin:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.lightBlue[100],
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      '¿Cuánta agua vas tomando?',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 100,
                          child: TextField(
                            controller: _controller,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              hintText: '______',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const Text(' ml'),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _registrar,
                      child: const Text('Registrar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.lightBlue,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
