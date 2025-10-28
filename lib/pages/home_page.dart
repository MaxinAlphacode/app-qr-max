// ignore_for_file: unused_element

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../pages/scan_page.dart'; // Asegúrate que esta ruta sea correcta

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

// ========================================================
// REGLA: Los métodos de extensión son para uso interno en Dart
// Se asume que el método 'withValues' fue definido en otro lugar
// ========================================================

class _IdCard extends StatelessWidget {
  final String nombre;
  final String idUsuario;
  final String fotoUrl;
  final String tipo;
  final DateTime fechaHora;

  const _IdCard({
    required this.nombre,
    required this.idUsuario,
    required this.fotoUrl,
    required this.tipo,
    required this.fechaHora,
  });

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    final dt = fechaHora.toLocal();
    final fechaFmt = '${two(dt.day)}/${two(dt.month)}/${dt.year} ${two(dt.hour)}:${two(dt.minute)}:${two(dt.second)}';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 520;

            Widget leftColumn({bool expanded = false}) {
              final inner = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/logo_sena.png',
                        height: 40,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                      const SizedBox(width: 8),
                      const Text('Aprendiz', style: TextStyle(color: Colors.black54)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      color: const Color(0xFFE8F5E9),
                      width: double.infinity,
                      height: 140,
                      child: (fotoUrl.isNotEmpty)
                          ? Image.network(fotoUrl, fit: BoxFit.cover)
                          : const Icon(Icons.person, size: 64, color: Colors.green),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    nombre.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('CC $idUsuario'),
                  const SizedBox(height: 2),
                  const Text('RH: B+', style: TextStyle(color: Colors.black87)),
                  const SizedBox(height: 12),
                  Container(
                    height: 36,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Colors.black, // Reemplazado por color plano
                          Colors.black, // Reemplazado por color plano
                          Colors.black, // Reemplazado por color plano
                          Colors.black, // Reemplazado por color plano
                          Colors.black, // Reemplazado por color plano
                        ],
                        stops: [0.05, 0.2, 0.45, 0.7, 0.95],
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: tipo == 'Salida' ? const Color(0xFFFFEBEE) : const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              tipo == 'Salida' ? Icons.logout : Icons.login,
                              size: 16,
                              color: tipo == 'Salida' ? Colors.red : const Color(0xFF2E7D32),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              tipo,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: tipo == 'Salida' ? Colors.red : const Color(0xFF2E7D32),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(child: Text('Fecha/Hora: $fechaFmt')),
                    ],
                  ),
                ],
              );
              if (expanded) return inner;
              return SizedBox(width: 240, child: inner);
            }

            final rightPane = Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6FA),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE3E6ED)),
              ),
              child: const Text(
                'Este carné es personal e intransferible; identifica al portador Aprendiz de la entidad. El uso indebido o la alteración del carné '
                'puede acarrear sanciones. Al presentarlo, el portador autoriza la verificación de su identidad y el registro de hora de ingreso o salida '
                'para fines institucionales.',
                textAlign: TextAlign.justify,
                style: TextStyle(fontSize: 12, height: 1.35, color: Colors.black87),
              ),
            );

            if (isNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  leftColumn(expanded: true),
                  const SizedBox(height: 12),
                  rightPane,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                leftColumn(),
                const SizedBox(width: 14),
                Expanded(child: rightPane),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HomePageState extends State<HomePage> {
  String? _scanResult;
  Map<String, dynamic>? _lastScanUser;
  DateTime? _lastScanTime;
  String? _lastScanTipo; 

  final supabase = Supabase.instance.client; // Inicialización de Supabase

  // ========================================================
  // MÉTODO _scanBarcode (REEMPLAZADO Y CORREGIDO)
  // ========================================================
  Future<void> _scanBarcode() async {
    final result = await Get.to(() => const ScanPage());
    
    if (result == null) return; // Escaneo cancelado

    final idUsuarioString = result.toString();

    setState(() => _scanResult = idUsuarioString);
    Get.snackbar('Lectura', _scanResult!, snackPosition: SnackPosition.BOTTOM);

    final idUsuario = int.tryParse(idUsuarioString);
    if (idUsuario == null) {
      _showScanResult('Error de formato', 'El código QR no contiene un ID numérico válido.', false, null);
      return;
    }

    try {
      // 1. OBTENER DATOS PERSONALES (NOMBRE, APELLIDO, CORREO, FOTO)
      final userDataList = await supabase
          .from('usuarios')
          .select('nombre, apellido, correo, foto') 
          .eq('id_usuario', idUsuario)
          .limit(1);

      if (userDataList.isEmpty) {
        // CASO 1: USUARIO NO REGISTRADO (MOSTRAR MENSAJE DE ERROR/REGISTRO)
        _showScanResult(
          'QR No Detectado',
          'El ID $idUsuario no corresponde a ningún usuario registrado. Por favor, regístrese aquí.',
          false,
          null,
        );
        return;
      }

      final userData = userDataList.first;
      final nombreCompleto = '${userData['nombre']} ${userData['apellido']}';
      final fotoUrl = (userData['foto'] ?? '').toString();
      final correo = (userData['correo'] ?? '').toString();

      // 2. DETERMINAR EL TIPO DE REGISTRO (INGRESO/SALIDA)
      final lastReadList = await supabase
          .from('lecturas')
          .select('tipo')
          .eq('lector_id', idUsuario)
          .order('creado', ascending: false)
          .limit(1);
      
      final lastTipo = lastReadList.isEmpty ? 'Salida' : lastReadList.first['tipo'] as String;
      final nextTipo = (lastTipo == 'Ingreso' || lastTipo == 'ingreso') ? 'Salida' : 'Ingreso';

      // 3. REGISTRAR LA NUEVA LECTURA
      final currentTime = DateTime.now().toUtc().toIso8601String();

      await supabase.from('lecturas').insert({
        'lector_id': idUsuario,
        'tipo': nextTipo,
        'contenido': idUsuarioString,
        'creado': currentTime,
      });

      // 4. ACTUALIZAR EL ESTADO Y MOSTRAR INFORMACIÓN DETALLADA
      if (mounted) {
        final scanTime = DateTime.now();
        final userDisplayData = {
          'id_usuario': idUsuario.toString(),
          'nombre': nombreCompleto,
          'correo': correo,
          'fotoUrl': fotoUrl,
          'tipo': nextTipo,
        };

        setState(() {
          _lastScanUser = userDisplayData;
          _lastScanTime = scanTime;
          _lastScanTipo = nextTipo;
        });

        _showScanResult(
          '$nextTipo Exitoso',
          'Registro de $nombreCompleto realizado correctamente.',
          true,
          userDisplayData,
          scanTime,
        );
      }
    } on PostgrestException catch (e) {
      _showScanResult('Error de Base de Datos', 'Fallo al conectar o consultar Supabase: ${e.message}', false, null);
    } catch (e) {
      _showScanResult('Error Desconocido', 'Ocurrió un error inesperado durante el escaneo: $e', false, null);
    }
  }


  // ========================================================
  // FUNCIÓN AUXILIAR PARA MOSTRAR EL DIÁLOGO CON DETALLE
  // ========================================================
  void _showScanResult(
    String title,
    String message,
    bool success,
    Map<String, dynamic>? userData,
    [DateTime? scanTime]
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title, style: TextStyle(color: success ? Colors.green.shade800 : Colors.red.shade800)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message),
              if (userData != null && success) ...[
                const Divider(),
                Center(
                  child: CircleAvatar(
                    radius: 40,
                    backgroundImage: userData['fotoUrl'].isNotEmpty
                        ? NetworkImage(userData['fotoUrl']) as ImageProvider
                        : null,
                    child: userData['fotoUrl'].isEmpty ? const Icon(Icons.person, size: 40) : null,
                  ),
                ),
                const SizedBox(height: 10),
                Text('👤 Nombre: ${userData['nombre']}'),
                Text('📧 Correo: ${userData['correo']}'),
                Text('🆔 ID: ${userData['id_usuario']}'),
                const SizedBox(height: 10),
                Text('🕒 Tipo: ${userData['tipo']}', style: TextStyle(fontWeight: FontWeight.bold, color: userData['tipo'] == 'Ingreso' ? Colors.green.shade800 : Colors.red.shade800)),
                if (scanTime != null)
                  Text('Fecha/Hora: ${scanTime.toLocal()}'),
              ],
              if (userData == null && !success) ...[
                const SizedBox(height: 10),
                // Opción de registro para QR no detectado
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    // Aquí puedes navegar a la pantalla de registro
                    // Ejemplo: Get.toNamed('/register');
                  },
                  child: const Text('Registrarse aquí'),
                ),
              ]
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Aceptar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    final String userId = (args['id_usuario'] ?? '').toString();
    final String nombre = (args['nombre'] ?? '').toString();
    final String apellido = (args['apellido'] ?? '').toString();
    // El botón Lectura estará siempre visible.
    // Mostrar siempre las opciones principales

    List<Widget> gridItems = [
      _buildOptionCard(
        icon: Icons.qr_code,
        text: 'QR',
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (_) => Scaffold(
              backgroundColor: const Color.fromARGB(255, 0, 0, 0),
              appBar: AppBar(title: const Text('Mi QR')),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          QrImageView(data: userId, size: 220),
                          const SizedBox(height: 16),
                          Text('$nombre $apellido', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          const Text('Muestra este código para que puedan registrarte con el escáner.',
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
_buildOptionCard(
  icon: Icons.developer_mode,
  text: 'Desarrollador',
  onTap: () => Get.defaultDialog(
    title: 'Desarrollador',
    content: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text('Profesional Cristian Garcia'),
        SizedBox(height: 12),
        Text('Edad: 22 años'),
        SizedBox(height: 12),
        Text('Celular: 320 000 000 000'),
        SizedBox(height: 12),
        Text('Correo: max@gmail.com'),
      ],
    ),
    textConfirm: 'Cerrar',
    confirmTextColor: Colors.white,
    onConfirm: () => Get.back(),
  ),
),


      // Segunda fila: Lectura y Usuarios
      _buildOptionCard(
        icon: Icons.qr_code_scanner,
        text: 'Escáner',
        onTap: _scanBarcode,
      ),
      _buildOptionCard(
        icon: Icons.person,
        text: 'Usuarios',
        onTap: () => Get.snackbar(
          'Usted ha pulsado en Usuarios', 
          '¿Como anda Cristian Garcia?',
          snackPosition: SnackPosition.BOTTOM, 
          backgroundColor: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.8),
          colorText: const Color.fromARGB(255, 0, 0, 0),
          duration: const Duration(seconds: 3),
        ),
),

    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Bemvindo, $nombre $apellido'),
        backgroundColor: const Color.fromARGB(255, 112, 0, 0),
        automaticallyImplyLeading: false,
        elevation: 2,
      ),
      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 14.0,
                mainAxisSpacing: 14.0,
                children: gridItems,
              ),
            ),
            if (_scanResult != null) ...[
              const SizedBox(height: 8),
              Text('Última lectura: $_scanResult'),
            ],
            if (_lastScanUser != null) ...[
              const SizedBox(height: 16),
              _ScanInfo(
                nombre:
                    '${_lastScanUser?['nombre'] ?? ''} ${_lastScanUser?['apellido'] ?? ''}'.trim(),
                fotoUrl: (_lastScanUser?['fotoUrl'] ?? '') as String,
                fechaHora: _lastScanTime!,
                tipo: _lastScanTipo ?? 'Ingreso',
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 112, 0, 0),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Get.offAllNamed('/'),
                icon: const Icon(Icons.logout, color: Colors.white),
                label: const Text('Cierra sesión', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color.fromARGB(255, 53, 53, 53),
      elevation: 6,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                height: 56,
                width: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.qr_code_scanner, size: 32, color: Colors.indigo), // Icono por defecto
              ),
              const SizedBox(height: 12),
              Text(
                text,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanInfo extends StatelessWidget {
  final String nombre;
  final String fotoUrl;
  final DateTime fechaHora;
  final String tipo; // Ingreso o Salida

  const _ScanInfo({
    required this.nombre,
    required this.fotoUrl,
    required this.fechaHora,
    required this.tipo,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundImage: (fotoUrl.isNotEmpty)
                  ? NetworkImage(fotoUrl) as ImageProvider
                  : null,
              child: fotoUrl.isEmpty ? const Icon(Icons.person) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nombre, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Tipo: $tipo'),
                  Text('Fecha/Hora: ${fechaHora.toLocal()}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// ¡Aquí termina el archivo! (Se eliminó la llave extra)