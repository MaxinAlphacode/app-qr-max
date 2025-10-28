import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  // Inicialización del controlador del escáner
  final MobileScannerController controller = MobileScannerController();
  
  // Flag para evitar procesar múltiples veces la detección
  bool _handled = false;

  @override
  void dispose() {
    // Es crucial detener el controlador al salir para liberar la cámara
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear QR')),
      body: Stack(
        children: [
          // 1. El Escáner de Código QR
          MobileScanner(
            controller: controller,
            onDetect: (capture) {
              if (_handled) return;
              final barcodes = capture.barcodes;
              if (barcodes.isNotEmpty) {
                _handled = true;
                // Detener el escáner y devolver el valor del QR a la pantalla anterior
                controller.stop();
                Navigator.of(context).pop(barcodes.first.rawValue);
              }
            },
          ),
          
          // 2. Guía Visual (Overlay opcional)
          // Esto ayuda al usuario a saber dónde enfocar el QR, aunque no es estrictamente necesario para la detección.
          Center(
            child: Container(
              width: 250, 
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2), 
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          // 3. Botón Cancelar
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: () {
                  controller.stop();
                  Navigator.of(context).pop(); // Vuelve sin resultado
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Cancelar'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}