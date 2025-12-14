import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'suscripcion_detail.dart';
import 'main.dart';

const List<String> marcasDisponibles = ['MSFT', 'AWS', 'ADOBE'];

class SuscripcionForm extends StatefulWidget {
  final String? id;
  final Map<String, dynamic>? data;
  final bool isEdit;
  final bool isNewTab;

  const SuscripcionForm({
    this.id,
    this.data,
    this.isEdit = false,
    this.isNewTab = false,
    super.key,
  });

  @override
  State<SuscripcionForm> createState() => _SuscripcionFormState();
}

class _SuscripcionFormState extends State<SuscripcionForm> {
  final formKey = GlobalKey<FormState>();
  
  final idSuscripcionCtrl = TextEditingController();
  final nombreClienteCtrl = TextEditingController();
  final montoCtrl = TextEditingController();
  final estadoCtrl = TextEditingController();
  final periodoCtrl = TextEditingController();
  final fechaInicioCtrl = TextEditingController();
  final fechaRenovacionCtrl = TextEditingController();
  final fechaVencimientoCtrl = TextEditingController();
  
  String? selectedMarca;

  @override
  void initState() {
    if (widget.data != null) {
      idSuscripcionCtrl.text = widget.data!['idSuscripcion'] ?? '';
      nombreClienteCtrl.text = widget.data!['nombreCliente'] ?? '';
      montoCtrl.text = widget.data!['monto'] ?? '';
      estadoCtrl.text = widget.data!['estado'] ?? '';
      periodoCtrl.text = widget.data!['periodo'] ?? '';
      fechaInicioCtrl.text = widget.data!['fechaInicio'] ?? '';
      fechaRenovacionCtrl.text = widget.data!['fechaRenovacion'] ?? '';
      fechaVencimientoCtrl.text = widget.data!['fechaVencimiento'] ?? '';
      selectedMarca = widget.data!['marca'] as String?;
    } else {
      estadoCtrl.text = 'Activa';
      periodoCtrl.text = 'Anual';
    }
    super.initState();
  }

  @override
  void dispose() {
    idSuscripcionCtrl.dispose();
    nombreClienteCtrl.dispose();
    montoCtrl.dispose();
    estadoCtrl.dispose();
    periodoCtrl.dispose();
    fechaInicioCtrl.dispose();
    fechaRenovacionCtrl.dispose();
    fechaVencimientoCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSuscripcion() async {
    if (!formKey.currentState!.validate() || selectedMarca == null) {
      return;
    }

    final data = {
      'idSuscripcion': idSuscripcionCtrl.text,
      'nombreCliente': nombreClienteCtrl.text,
      'monto': montoCtrl.text,
      'estado': estadoCtrl.text,
      'periodo': periodoCtrl.text,
      'fechaInicio': fechaInicioCtrl.text,
      'fechaRenovacion': fechaRenovacionCtrl.text,
      'fechaVencimiento': fechaVencimientoCtrl.text,
      'marca': selectedMarca,
    };

    if (widget.id == null) {
      await FirebaseFirestore.instance
          .collection('suscripciones')
          .add(data);
      if (context.mounted) {
         Navigator.pop(context);
         appScaffoldKey.currentState?.setTab(0); 

         ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('Suscripción agregada con éxito!')),
         );
      }
    } else {
      await FirebaseFirestore.instance
          .collection('suscripciones')
          .doc(widget.id)
          .update(data);
      if (context.mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  Widget _buildTextField(TextEditingController controller, String label, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: MyApp.primaryBlue, width: 2.0),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Campo requerido';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isEdit ? 'Editar Suscripción' : 'Agregar Suscripción';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        automaticallyImplyLeading: !widget.isNewTab,
      ),
      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 15.0),
                child: DropdownButtonFormField<String>(
                  value: selectedMarca,
                  decoration: const InputDecoration(
                    labelText: 'Marca',
                    border: OutlineInputBorder(),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: MyApp.primaryBlue, width: 2.0),
                    ),
                  ),
                  hint: const Text('Selecciona una marca'),
                  items: marcasDisponibles.map((String marca) {
                    return DropdownMenuItem<String>(
                      value: marca,
                      child: Text(marca),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      selectedMarca = newValue;
                    });
                  },
                  validator: (value) => value == null ? 'Selecciona la marca' : null,
                ),
              ),
              _buildTextField(idSuscripcionCtrl, 'ID de Suscripción'),
              _buildTextField(nombreClienteCtrl, 'Nombre del Cliente'),
              _buildTextField(montoCtrl, 'Monto (USD)', isNumber: true),
              _buildTextField(estadoCtrl, 'Estado'),
              _buildTextField(periodoCtrl, 'Periodo de Suscripción'),
              _buildTextField(fechaInicioCtrl, 'Fecha de Inicio (ej: DD/MM/AAAA)'),
              _buildTextField(fechaRenovacionCtrl, 'Fecha de Renovación'),
              _buildTextField(fechaVencimientoCtrl, 'Fecha de Vencimiento'),
              
              const SizedBox(height: 30),
              
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: MyApp.primaryBlue,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: Text(
                  widget.id == null ? 'GUARDAR SUSCRIPCIÓN' : 'ACTUALIZAR SUSCRIPCIÓN',
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                ),
                onPressed: _saveSuscripcion,
              ),
            ],
          ),
        ),
      ),
    );
  }
}