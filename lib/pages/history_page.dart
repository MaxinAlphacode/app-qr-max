import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  bool _loading = true;
  String? _error;
  List<dynamic> _items = [];
  String? _userId;
  StreamSubscription<List<Map<String, dynamic>>>? _lecturasSub;

  @override
  void initState() {
    super.initState();
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    _userId = (args['id_usuario'] ?? '').toString();
    _subscribeRealtime();
    _load();
  }

  @override
  void dispose() {
    _lecturasSub?.cancel();
    super.dispose();
  }

  void _subscribeRealtime() {
    if ((_userId ?? '').isEmpty) return;
    // Escuchar cambios en lecturas del lector actual
    _lecturasSub?.cancel();
    _lecturasSub = Supabase.instance.client
        .from('lecturas')
        .stream(primaryKey: ['id'])
        .eq('lector_id', _userId!)
        .listen((_) {
      // Cuando haya un cambio (insert/actualización), recargar lista
      if (mounted) {
        _load();
      }
    });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final String userId = (_userId ?? '');
      if (userId.isEmpty) {
        setState(() => _error = 'Falta id_usuario para filtrar el histórico (Get.arguments)');
        return;
      }
      final query = Supabase.instance.client
          .from('lecturas_view')
          .select('id, lector_id, usuario_id, contenido, tipo, creado_en, foto')
          .eq('lector_id', userId)
          .order('id', ascending: false)
          .limit(50);
      final data = await query;
      setState(() {
        _items = data as List<dynamic>;
      });
      // Diagnóstico en consola
      // ignore: avoid_print
      print('[HistoryPage] userId=$userId, items=${_items.length}');
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    String fmt(String iso) {
      if (iso.isEmpty) return '-';
      final dt = DateTime.tryParse(iso)?.toLocal();
      if (dt == null) return iso;
      String two(int n) => n.toString().padLeft(2, '0');
      return '${two(dt.day)}/${two(dt.month)}/${dt.year} ${two(dt.hour)}:${two(dt.minute)}:${two(dt.second)}';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Histórico de lecturas')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('No se pudo cargar el histórico:\n$_error'),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: _items.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 80),
                            Icon(Icons.history, size: 64, color: Colors.black26),
                            SizedBox(height: 12),
                            Center(child: Text('Aún no hay lecturas registradas')),
                            SizedBox(height: 80),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(12),
                          itemCount: _items.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final row = _items[index] as Map<String, dynamic>;
                            final contenido = (row['contenido'] ?? '').toString();
                            final creado = (row['creado_en'] ?? '').toString();
                            final tipo = (row['tipo'] ?? '').toString();
                            final foto = (row['foto'] ?? '').toString();
                            return Card(
                              child: ListTile(
                                leading: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    CircleAvatar(
                                      radius: 24,
                                      backgroundColor: const Color(0xFFEAF2FF),
                                      backgroundImage: (foto.isNotEmpty) ? NetworkImage(foto) : null,
                                      child: foto.isEmpty ? const Icon(Icons.person, color: Colors.indigo) : null,
                                    ),
                                    Positioned(
                                      right: -4,
                                      bottom: -4,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        padding: const EdgeInsets.all(2),
                                        child: Icon(
                                          tipo == 'Salida' ? Icons.logout : Icons.login,
                                          size: 14,
                                          color: tipo == 'Salida' ? Colors.red : Colors.indigo,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                title: Text(contenido.isEmpty ? '(sin contenido)' : contenido,
                                    style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text(fmt(creado)),
                                trailing: Text(tipo.isEmpty ? '-' : tipo,
                                    style: TextStyle(
                                      color: tipo == 'Salida' ? Colors.red : Colors.indigo,
                                      fontWeight: FontWeight.w600,
                                    )),
                              ),
                            );
                          },
                        ),
                ),
    );
  }
}
// ¡Aquí termina el archivo! (Se eliminó la llave extra)