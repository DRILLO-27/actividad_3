import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart'; // generado por FlutterFire CLI

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Consultorio Médico',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.green[50],
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green[700],
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      home: const CitasScreen(),
    );
  }
}

class CitasScreen extends StatefulWidget {
  const CitasScreen({super.key});

  @override
  State<CitasScreen> createState() => _CitasScreenState();
}

class _CitasScreenState extends State<CitasScreen> {
  final TextEditingController pacienteController = TextEditingController();
  final TextEditingController motivoController = TextEditingController();
  final TextEditingController fechaController = TextEditingController();

  final CollectionReference citasCollection =
      FirebaseFirestore.instance.collection('citas_prueba');

  Future<void> agregarCita() async {
    if (pacienteController.text.isEmpty ||
        motivoController.text.isEmpty ||
        fechaController.text.isEmpty) return;

    await citasCollection.add({
      'paciente': pacienteController.text,
      'motivo': motivoController.text,
      'fecha_cita': fechaController.text,
      'fecha_registro': FieldValue.serverTimestamp(),
    });

    pacienteController.clear();
    motivoController.clear();
    fechaController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.medical_services, size: 28),
            SizedBox(width: 8),
            Text('Consultorio Médico'),
          ],
        ),
        backgroundColor: Colors.green[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: pacienteController,
              decoration: InputDecoration(
                labelText: 'Paciente',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: motivoController,
              decoration: InputDecoration(
                labelText: 'Motivo de la consulta',
                prefixIcon: const Icon(Icons.note),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: fechaController,
              decoration: InputDecoration(
                labelText: 'Fecha de la cita (YYYY-MM-DD)',
                prefixIcon: const Icon(Icons.calendar_today),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: agregarCita,
              child: const Text('Agregar Cita'),
            ),
            const SizedBox(height: 24),
            const Text(
              'Lista de Citas',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: citasCollection
                    .orderBy('fecha_registro', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('No hay citas registradas'));
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      final fechaRegistro = data['fecha_registro'] != null
                          ? (data['fecha_registro'] as Timestamp).toDate()
                          : null;
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        margin: const EdgeInsets.symmetric(
                            vertical: 6, horizontal: 0),
                        child: ListTile(
                          leading: const Icon(Icons.medical_services,
                              color: Colors.green),
                          title: Text(data['paciente'] ?? ''),
                          subtitle: Text(
                              'Motivo: ${data['motivo'] ?? ''}\nCita: ${data['fecha_cita'] ?? ''}\nRegistrado: ${fechaRegistro ?? 'N/A'}'),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
