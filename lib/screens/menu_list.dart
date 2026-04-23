import 'package:flutter/material.dart';
import '../widgets/bottom_nav.dart';
import '../services/receta_service.dart';
import '../database/favoritos.dart';

class MenuList extends StatefulWidget {
  const MenuList({super.key});

  @override
  State<MenuList> createState() => _MenuListState();
}

class _MenuListState extends State<MenuList> {
  final Color primaryGreen = const Color(0xFF4CAF50);
  final Color darkText = const Color(0xFF2D3142);
  final TextEditingController _searchController = TextEditingController();

  // Todos los platillos aplanados
  List<Map> _todos = [];
  List<Map> _filtrados = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarTodos();
    _searchController.addListener(_onSearch);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _cargarTodos() async {
    // Aprovecha el índice ya cacheado; si no, lo carga una sola vez
    final index = await RecetaService.getIndex();
    final letras = index.keys.toList();

    // Carga todas las letras en paralelo
    final resultados = await Future.wait(
      letras.map((l) => RecetaService.getPorLetra(l)),
    );

    final lista = <Map>[];
    for (final recetas in resultados) {
      lista.addAll(recetas);
    }

    // Ordena alfabéticamente por nombre
    lista.sort(
      (a, b) => (a['nombre'] as String).compareTo(b['nombre'] as String),
    );

    if (!mounted) return;
    setState(() {
      _todos = lista;
      _filtrados = lista;
      _cargando = false;
    });
  }

  void _onSearch() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filtrados = _todos;
      } else {
        _filtrados = _todos
            .where((r) => (r['nombre'] as String).toLowerCase().contains(query))
            .toList();
      }
    });
  }

  void _abrirDetalle(Map receta) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (_) => _DetalleModal(
        nombre: receta['nombre'] as String? ?? 'Receta',
        data: receta['data'],
        primaryGreen: primaryGreen,
        darkText: darkText,
      ),
    );
  }

  Widget _sectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: primaryGreen),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Menú 🍽️",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: darkText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _cargando
                        ? "Cargando platillos..."
                        : "${_todos.length} platillos disponibles",
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),

            // ── Barra de búsqueda ────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Buscar platillo...",
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              Icons.close,
                              color: Colors.grey[400],
                              size: 18,
                            ),
                            onPressed: () {
                              _searchController.clear();
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Lista ────────────────────────────────────────────────
            Expanded(
              child: _cargando
                  ? Center(
                      child: CircularProgressIndicator(color: primaryGreen),
                    )
                  : _filtrados.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 48,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Sin resultados para\n\"${_searchController.text}\"",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      itemCount: _filtrados.length,
                      // Clave para evitar rebuilds innecesarios
                      itemBuilder: (context, index) {
                        final receta = _filtrados[index];
                        final nombre =
                            receta['nombre'] as String? ?? "Sin nombre";
                        final letra = (receta['letra'] as String? ?? '')
                            .toUpperCase();

                        return _RecetaTile(
                          nombre: nombre,
                          letra: letra,
                          primaryGreen: primaryGreen,
                          onTap: () => _abrirDetalle(receta),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }
}

// Widget separado para evitar rebuilds del árbol completo al buscar
class _RecetaTile extends StatelessWidget {
  final String nombre;
  final String letra;
  final Color primaryGreen;
  final VoidCallback onTap;

  const _RecetaTile({
    required this.nombre,
    required this.letra,
    required this.primaryGreen,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: primaryGreen.withOpacity(0.12),
          child: Text(
            letra.isNotEmpty ? letra[0] : "?",
            style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          nombre,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: Colors.grey[400],
        ),
        onTap: onTap,
      ),
    );
  }
}

// ── Modal de detalle reutilizable con botón guardar ───────────────────────────

class _DetalleModal extends StatefulWidget {
  final String nombre;
  final dynamic data;
  final Color primaryGreen;
  final Color darkText;

  const _DetalleModal({
    required this.nombre,
    required this.data,
    required this.primaryGreen,
    required this.darkText,
  });

  @override
  State<_DetalleModal> createState() => _DetalleModalState();
}

class _DetalleModalState extends State<_DetalleModal> {
  bool _guardado = false;
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    _verificar();
  }

  Future<void> _verificar() async {
    final es = await FavoritosService.esFavorito(widget.nombre);
    if (mounted) setState(() => _guardado = es);
  }

  Future<void> _toggleFavorito() async {
    if (_cargando) return;
    setState(() => _cargando = true);
    if (_guardado) {
      await FavoritosService.eliminar(widget.nombre);
      if (mounted)
        setState(() {
          _guardado = false;
          _cargando = false;
        });
    } else {
      final ok = await FavoritosService.guardar(widget.nombre);
      if (mounted)
        setState(() {
          _guardado = ok;
          _cargando = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      builder: (_, scrollController) => Column(
        children: [
          // ── Handle + título + botón guardar ──────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        widget.nombre,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: widget.darkText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: _toggleFavorito,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: _guardado
                              ? widget.primaryGreen
                              : const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: _cargando
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: _guardado
                                      ? Colors.white
                                      : widget.primaryGreen,
                                ),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _guardado
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    size: 16,
                                    color: _guardado
                                        ? Colors.white
                                        : widget.primaryGreen,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    _guardado ? "Guardado" : "Guardar",
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: _guardado
                                          ? Colors.white
                                          : widget.primaryGreen,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: Colors.grey.withOpacity(0.15)),
              ],
            ),
          ),

          // ── Contenido scrolleable ─────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionHeader(Icons.restaurant_menu, "Ingredientes"),
                  const SizedBox(height: 10),
                  ...(widget.data['ingredients'] as List? ?? []).map(
                    (i) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: widget.primaryGreen,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(i.toString())),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  _sectionHeader(Icons.menu_book, "Preparación"),
                  const SizedBox(height: 10),
                  ...(widget.data['directions'] as List? ?? [])
                      .asMap()
                      .entries
                      .map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 10,
                                backgroundColor: widget.primaryGreen,
                                child: Text(
                                  "${e.key + 1}",
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(e.value.toString())),
                            ],
                          ),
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

  Widget _sectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: widget.primaryGreen),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
