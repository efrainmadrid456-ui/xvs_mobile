import 'package:flutter/material.dart';
import 'suscripcion_detail.dart';
import 'main.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  final String companyImageUrl =
      'https://media.licdn.com/dms/image/v2/C4E1BAQH8SjKcDq1CgQ/company-background_10000/company-background_10000/0/1584482674550?e=2147483647&v=beta&t=CiktoSbzAtNpcVpYj-2JoRQycLY-yteawLEWCBGAP6Q';

  Future<void> _performSearch(BuildContext context, String query) async {
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, ingresa un ID o nombre de cliente.')),
      );
      return;
    }

    final sanitizedQuery = query.trim().toLowerCase();

    // 1. Mostrar indicador de carga
    final overlay = Overlay.of(context).context;
    showDialog(
      context: overlay,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      // Intentar buscar por ID de suscripción (campo 'idSuscripcion')
      QuerySnapshot resultId = await FirebaseFirestore.instance
          .collection('suscripciones')
          .where('idSuscripcion', isEqualTo: query)
          .limit(1)
          .get();

      DocumentSnapshot? foundDoc;
      
      if (resultId.docs.isNotEmpty) {
        foundDoc = resultId.docs.first;
      } else {
        // Si no se encuentra por ID, intentar buscar por Nombre de Cliente (campo 'nombreCliente')
        // Nota: La búsqueda de subcadenas o "like" es limitada en Firestore.
        // Haremos una búsqueda por igualdad estricta en 'nombreCliente'
        QuerySnapshot resultClient = await FirebaseFirestore.instance
            .collection('suscripciones')
            .where('nombreCliente', isEqualTo: query)
            .limit(1)
            .get();
        
        if (resultClient.docs.isNotEmpty) {
          foundDoc = resultClient.docs.first;
        }
      }

      // 2. Ocultar indicador de carga
      Navigator.of(overlay).pop();

      if (foundDoc != null) {
        // Encontrado: Navegar a la pantalla de detalle
        final data = foundDoc.data() as Map<String, dynamic>;
        
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (ctx) => SuscripcionDetail(
              id: foundDoc!.id,
              data: data,
              isNew: false,
            ),
          ),
        );
      } else {
        // No encontrado
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se encontró ninguna suscripción para: "$query"')),
        );
      }
    } catch (e) {
      // 2. Ocultar indicador de carga en caso de error
      Navigator.of(overlay).pop();

      // Manejo de errores de Firebase
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al buscar: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchCtrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Búsqueda de Suscripción')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Search',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            TextField(
              controller: searchCtrl,
              decoration: InputDecoration(
                labelText: 'ID de suscripción o Cliente',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search, color: MyApp.primaryBlue),
                  onPressed: () => _performSearch(context, searchCtrl.text),
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (value) => _performSearch(context, value),
            ),
            const SizedBox(height: 40),

            const Text(
              "WHAT'S NEW TODAY",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),

            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                companyImageUrl,
                fit: BoxFit.cover,
                height: 200,
                width: double.infinity,
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'REDEFINE YOUR CLOUD BUSINESS',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: MyApp.primaryBlue),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const Text(
              'Change in The Channel is Constant And, With That, Cloud Demand Becomes More Complex. Ingram Micro Aims To Provide Partners With The Expertise And Guidance Needed To Achieve And Surpass Their Business Goals.',
              textAlign: TextAlign.justify,
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}