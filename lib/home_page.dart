import 'package:flutter/material.dart';
import 'main.dart';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int totalSuscripciones = 0;
  Map<String, double> marcaData = {};
  bool isLoading = true;

  final String userName = "Efrain";
  final Map<String, Color> marcaColores = const {
    'MSFT': MyApp.primaryBlue, 
    'AWS': Colors.deepOrange,
    'ADOBE': Colors.orange,
  };

  @override
  void initState() {
    super.initState();
    _fetchSuscripcionData();
  }

  Future<void> _fetchSuscripcionData() async {
    setState(() {
      isLoading = true;
    });

    try {
      final QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('suscripciones').get();
      
      final newTotal = snapshot.docs.length;
      final Map<String, int> counts = {};

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final marca = data['marca'] as String? ?? 'OTRO';
        counts[marca] = (counts[marca] ?? 0) + 1;
      }

      final Map<String, double> newMarcaData = {};
      if (newTotal > 0) {
        counts.forEach((marca, count) {
          newMarcaData[marca] = count / newTotal;
        });
      }

      setState(() {
        totalSuscripciones = newTotal;
        marcaData = newMarcaData;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      // Opcional: Mostrar un Snackbar con el error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar datos: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hola, $userName'),
        automaticallyImplyLeading: false,
      ),
      body: isLoading 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dashboard',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Suscripciones Activas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(
                            'Al día son: ${totalSuscripciones.toString()} suscripciones activas',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  const Text(
                    'Distribución Porcentual de Suscriptores',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  Center(
                    child: SizedBox(
                      width: 250,
                      height: 250,
                      child: CustomPaint(
                        painter: PieChartPainter(
                          data: marcaData,
                          colors: marcaColores,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  ...marcaData.keys.map((key) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          color: marcaColores[key] ?? Colors.grey,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '$key: ${(marcaData[key]! * 100).toStringAsFixed(1)}%',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  )).toList(),
                ],
              ),
            ),
    );
  }
}

class PieChartPainter extends CustomPainter {
  final Map<String, double> data;
  final Map<String, Color> colors;

  PieChartPainter({required this.data, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    double startAngle = 0;

    data.forEach((key, value) {
      final sweepAngle = 2 * math.pi * value;
      final paint = Paint()..color = colors[key] ?? Colors.grey;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );
      
      startAngle += sweepAngle;
    });
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}