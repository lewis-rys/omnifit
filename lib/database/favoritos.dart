import 'package:flutter/foundation.dart';
import 'package:mongo_dart/mongo_dart.dart' show ObjectId;
import '../database/mongo_conexion.dart';
import '../database/sesion.dart';

class FavoritosService {
  /// Guarda una receta como favorita del usuario actual.
  static Future<bool> guardar(String nombreReceta) async {
    final userId = Session.userId;
    if (userId == null) {
      debugPrint('FavoritosService: userId null — sesión no activa');
      return false;
    }

    try {
      // Evitar duplicado
      final existente = await MongoService.lugares.findOne({
        'idUsuario': userId,
        'nombre': nombreReceta,
      });
      if (existente != null) return false;

      await MongoService.lugares.insertOne({
        '_id': ObjectId(),
        'idUsuario': userId,
        'nombre': nombreReceta,
        'guardadoEn': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      debugPrint('FavoritosService.guardar error: $e');
      return false;
    }
  }

  /// Verifica si una receta ya está guardada.
  static Future<bool> esFavorito(String nombreReceta) async {
    final userId = Session.userId;
    if (userId == null) return false;
    try {
      final r = await MongoService.lugares.findOne({
        'idUsuario': userId,
        'nombre': nombreReceta,
      });
      return r != null;
    } catch (e) {
      debugPrint('FavoritosService.esFavorito error: $e');
      return false;
    }
  }

  /// Elimina una receta de favoritos.
  static Future<void> eliminar(String nombreReceta) async {
    final userId = Session.userId;
    if (userId == null) return;
    try {
      await MongoService.lugares.deleteOne({
        'idUsuario': userId,
        'nombre': nombreReceta,
      });
    } catch (e) {
      debugPrint('FavoritosService.eliminar error: $e');
    }
  }
}
