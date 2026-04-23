import 'package:flutter/material.dart';
import '../../database/favoritos.dart';

class CatalogCard extends StatefulWidget {
  final String emoji;
  final String title;
  final String nutrients;

  const CatalogCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.nutrients,
  });

  @override
  State<CatalogCard> createState() => _CatalogCardState();
}

class _CatalogCardState extends State<CatalogCard> {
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
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emoji + botón guardar en la misma fila
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.emoji, style: const TextStyle(fontSize: 22)),
                GestureDetector(
                  onTap: _toggleFavorito,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _cargando
                        ? const SizedBox(
                            key: ValueKey('loading'),
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF4CAF50),
                            ),
                          )
                        : Icon(
                            key: ValueKey(_guardado),
                            _guardado
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 20,
                            color: _guardado ? _green : Colors.grey[400],
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Título
            Text(
              widget.title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: _darkText,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),

            // Nutrientes
            Text(
              widget.nutrients,
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 10),

            // Botón guardar completo
            GestureDetector(
              onTap: _toggleFavorito,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: _guardado ? _green : const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    _guardado ? "Guardado ✓" : "Guardar",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _guardado ? Colors.white : _green,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
