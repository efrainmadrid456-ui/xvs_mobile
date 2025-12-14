import 'package:flutter/material.dart';
import 'suscripcion_form.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart';
import 'main.dart'; // Para acceder a MyApp.primaryBlue

const Map<String, String> logoUrls = {
  'MSFT': 'https://anachart.com/wp-content/uploads/ticker_logos/msft.png',
  'AWS': 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/fc/Amazon_Web_Services_2025.svg/330px-Amazon_Web_Services_2025.svg.png',
  'ADOBE': 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/4c/Adobe_Creative_Cloud_rainbow_icon.svg/1200px-Adobe_Creative_Cloud_rainbow_icon.svg.png',
};

class SuscripcionDetail extends StatelessWidget {
  final String id;
  final Map<String, dynamic> data;
  final bool isNew;

  const SuscripcionDetail({
    required this.id,
    required this.data,
    this.isNew = false,
    super.key,
  });

  Future<void> _deleteSuscripcion(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar suscripción'),
        content: const Text('¿Estás seguro de eliminar esta suscripción?'),
        actions: [
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: const Text('Eliminar'),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('suscripciones')
          .doc(id)
          .delete();
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst); // Volver al inicio
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suscripción eliminada con éxito.')),
        );
      }
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final marca = data['marca'] ?? 'N/A';
    final logoUrl = logoUrls[marca] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Suscripción'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SuscripcionForm(
                    id: id,
                    data: data,
                    isEdit: true,
                    isNewTab: false,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteSuscripcion(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalle de suscripcion',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            
            Text(
              data['idSuscripcion'] ?? id,
              style: const TextStyle(fontSize: 18, color: Colors.black54),
            ),
            const Divider(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'USD \$${data['monto'] ?? '0.00'}',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: MyApp.primaryBlue),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      data['nombreCliente'] ?? 'Cliente No Especificado',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Marca: $marca',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
                if (logoUrl.isNotEmpty) 
                  Image.network(
                    logoUrl,
                    height: 50,
                    width: 50,
                    fit: BoxFit.contain,
                  ),
              ],
            ),
            const Divider(height: 30),

            _buildDetailRow('Estado', data['estado'] ?? 'Pendiente'),
            _buildDetailRow('Periodo', data['periodo'] ?? 'Anual'),
            _buildDetailRow('Fecha de Inicio', data['fechaInicio'] ?? 'N/A'),
            _buildDetailRow('Fecha de Renovación', data['fechaRenovacion'] ?? 'N/A'),
            _buildDetailRow('Fecha de Vencimiento', data['fechaVencimiento'] ?? 'N/A'),
            
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}