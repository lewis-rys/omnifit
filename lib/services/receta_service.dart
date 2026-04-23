import 'dart:convert';
import 'package:flutter/services.dart';

class RecetaService {
  // Caché en memoria por letra
  static final Map<String, List<Map>> _cache = {};

  // Caché del index.json para no leerlo múltiples veces
  static Map? _index;

  // Preload en progreso para evitar cargas duplicadas simultáneas
  static final Map<String, Future<List<Map>>> _pendingLoads = {};

  /// Consulta rápida: ¿ya está esta letra en caché?
  static bool isLetraCached(String letra) => _cache.containsKey(letra);

  /// Expone el índice completo (lo carga si aún no existe)
  static Future<Map> getIndex() async {
    if (_index != null) return _index!;
    await preloadIndex();
    return _index!;
  }

  /// Precarga el index.json al iniciar la app (llamar en main.dart o initState)
  static Future<void> preloadIndex() async {
    if (_index != null) return;
    final indexRaw = await rootBundle.loadString('assets/recetas/index.json');
    _index = json.decode(indexRaw);
  }

  /// Precarga varias letras en paralelo (ej: las más usadas)
  static Future<void> preloadLetras(List<String> letras) async {
    await preloadIndex();
    await Future.wait(letras.map((l) => getPorLetra(l)));
  }

  static Future<List<Map>> getPorLetra(String letra) async {
    // 1. Caché hit: retorno inmediato
    if (_cache.containsKey(letra)) return _cache[letra]!;

    // 2. Si ya hay una carga en progreso para esta letra, reutilizarla
    if (_pendingLoads.containsKey(letra)) return _pendingLoads[letra]!;

    // 3. Iniciar carga y registrarla como pendiente
    final future = _cargarLetra(letra);
    _pendingLoads[letra] = future;

    try {
      final result = await future;
      return result;
    } finally {
      _pendingLoads.remove(letra);
    }
  }

  static Future<List<Map>> _cargarLetra(String letra) async {
    // Leer index.json desde caché o disco (una sola vez en toda la app)
    _index ??= json.decode(
      await rootBundle.loadString('assets/recetas/index.json'),
    );

    final archivos = (_index![letra] as List?) ?? [];
    if (archivos.isEmpty) {
      _cache[letra] = [];
      return [];
    }

    // Cargar TODOS los archivos de la letra en paralelo (mayor ganancia)
    final futures = archivos.map((file) async {
      final path = 'assets/recetas/index/$letra/$file';
      try {
        final data = await rootBundle.loadString(path);
        final jsonData = json.decode(data);
        return <String, dynamic>{
          'nombre':
              jsonData['title'] ??
              file.toString().replaceAll('.json', '').replaceAll('-', ' '),
          'letra': letra,
          'data': jsonData,
        };
      } catch (_) {
        return null;
      }
    });

    final results = await Future.wait(futures);

    final recetas = results
        .whereType<Map<String, dynamic>>()
        .cast<Map>()
        .toList();

    _cache[letra] = recetas;
    return recetas;
  }

  /// Limpia el caché si se necesita liberar memoria
  static void clearCache() {
    _cache.clear();
    _index = null;
  }
}
