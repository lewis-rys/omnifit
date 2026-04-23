import 'package:flutter/material.dart';
import '../../database/favoritos.dart';

class RecipeCard extends StatefulWidget {
  final String title;
  final String ingredients;

  const RecipeCard({super.key, required this.title, required this.ingredients});

  @override
  State<RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends State<RecipeCard> {
  static const Color _green = Color(0xFF4CAF50);
  static const Color _darkText = Color(0xFF2D3142);

  bool _guardado = false;
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    _verificarFavorito();
  }

  Future<void> _verificarFavorito() async {
    final es = await FavoritosService.esFavorito(widget.title);
    if (mounted) setState(() => _guardado = es);
  }

  Future<void> _toggleFavorito() async {
    if (_cargando) return;
    setState(() => _cargando = true);

    if (_guardado) {
      await FavoritosService.eliminar(widget.title);
      if (mounted) {
        setState(() {
          _guardado = false;
          _cargando = false;
        });
        _mostrarSnack("Eliminado de favoritos");
      }
    } else {
      final ok = await FavoritosService.guardar(widget.title);
      if (mounted) {
        setState(() {
          _guardado = ok || _guardado;
          _cargando = false;
        });
        _mostrarSnack(
          ok ? "¡Guardado en favoritos! 🌿" : "Ya está en favoritos",
        );
      }
    }
  }

  void _mostrarSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w500)),
        backgroundColor: _green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Ícono decorativo
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.restaurant_menu_rounded,
              color: _green,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),

          // Texto
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.ingredients,
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Botón guardar
          GestureDetector(
            onTap: _toggleFavorito,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: _guardado ? _green : const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: _cargando
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _guardado
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 14,
                          color: _guardado ? Colors.white : _green,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _guardado ? "Guardado" : "Guardar",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _guardado ? Colors.white : _green,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
