import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ITTrackApp());
}

class ITTrackApp extends StatelessWidget {
  const ITTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IT-Track',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1565C0),
        useMaterial3: true,
      ),
      home: const HomeDashboard(),
    );
  }
}

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  final CollectionReference _tickets =
      FirebaseFirestore.instance.collection('tickets');

  final List<String> _estados = [
    'Ticket recibido',
    'Técnico asignado',
    'En diagnóstico',
    'En reparación',
    'Incidencia resuelta'
  ];

  // CREATE: Crear nuevo ticket
  void _mostrarFormularioCrear() {
    final tituloCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String prioridad = 'Media';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: StatefulBuilder(
          builder: (context, setModalState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Nuevo Reporte Técnico',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                controller: tituloCtrl,
                decoration: const InputDecoration(
                    labelText: 'Falla (ej. Sin red Wi-Fi)',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                    labelText: 'Descripción breve / Ubicación',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: prioridad,
                decoration: const InputDecoration(
                    labelText: 'Prioridad SLA', border: OutlineInputBorder()),
                items: ['Baja', 'Media', 'Alta', 'Crítica']
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (val) => setModalState(() => prioridad = val!),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.send),
                label: const Text('Enviar Ticket a Soporte TI'),
                onPressed: () async {
                  if (tituloCtrl.text.isNotEmpty) {
                    await _tickets.add({
                      'titulo': tituloCtrl.text,
                      'descripcion': descCtrl.text,
                      'prioridad': prioridad,
                      'pasoActual': 0,
                      'tecnico': 'Ing. Carlos Méndez',
                      'fecha': FieldValue.serverTimestamp(),
                    });
                    if (mounted) Navigator.pop(ctx);
                  }
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // UPDATE: Avanzar etapa de rastreo tipo delivery
  Future<void> _avanzarEstado(String docId, int pasoActual) async {
    if (pasoActual < _estados.length - 1) {
      await _tickets.doc(docId).update({'pasoActual': pasoActual + 1});
    }
  }

  // DELETE: Eliminar ticket cerrado/cancelado
  Future<void> _eliminarTicket(String docId) async {
    await _tickets.doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('IT-Track | Soporte Móvil'),
        centerTitle: true,
      ),
      // READ: Lectura en tiempo real desde Cloud Firestore
      body: StreamBuilder<QuerySnapshot>(
        stream: _tickets.orderBy('fecha', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(
                child: Text('Sin incidencias activas. Presiona + para reportar.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final id = docs[index].id;
              final int paso = data['pasoActual'] ?? 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(data['titulo'] ?? '',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                          Chip(label: Text(data['prioridad'] ?? 'Media')),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () => _eliminarTicket(id),
                          )
                        ],
                      ),
                      Text(data['descripcion'] ?? ''),
                      const SizedBox(height: 8),
                      Text('Asignado: ${data['tecnico']}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      const Divider(),
                      LinearProgressIndicator(
                        value: (paso + 1) / _estados.length,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Estado: ${_estados[paso]}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1565C0))),
                          if (paso < _estados.length - 1)
                            TextButton(
                              onPressed: () => _avanzarEstado(id, paso),
                              child: const Text('Avanzar etapa >'),
                            )
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _mostrarFormularioCrear,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Ticket'),
      ),
    );
  }
}