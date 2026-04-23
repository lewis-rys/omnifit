import 'package:flutter/material.dart';
import '../widgets/input_field.dart';
import '../widgets/recipe_card.dart';
import '../widgets/bottom_nav.dart';
import '../services/receta_service.dart';
import '../database/sesion.dart';
import '../database/favoritos.dart';

class HealthDashboard extends StatefulWidget {
  const HealthDashboard({super.key});

  @override
  State<HealthDashboard> createState() => _HealthDashboardState();
}

class _HealthDashboardState extends State<HealthDashboard> {
  final pesoController = TextEditingController();
  final alturaController = TextEditingController();

  double imc = 0;
  String estado = "";

  final Color primaryGreen = const Color(0xFF4CAF50);
  final Color accentGreen = const Color(0xFFE8F5E9);
  final Color darkText = const Color(0xFF2D3142);

  @override
  void initState() {
    super.initState();
    RecetaService.preloadIndex().then((_) {
      RecetaService.preloadLetras(['a', 'e', 'p', 's', 'c', 'l', 'm']);
    });
  }

  void calcularIMC() {
    final peso = double.tryParse(pesoController.text);
    final alturaCm = double.tryParse(alturaController.text);
    if (peso == null || alturaCm == null || alturaCm == 0) return;
    final alturaM = alturaCm / 100;
    final resultado = peso / (alturaM * alturaM);
    setState(() {
      imc = resultado;
      if (resultado < 18.5)
        estado = "Bajo peso";
      else if (resultado < 25)
        estado = "Normal";
      else if (resultado < 30)
        estado = "Sobrepeso";
      else
        estado = "Obesidad";
    });
  }

  Color getIMCColor() {
    if (imc == 0) return Colors.grey;
    if (imc < 18.5) return Colors.blueAccent;
    if (imc < 25) return Colors.green;
    if (imc < 30) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  Widget _buildCatalogo() {
    final categorias = [
      ...List.generate(8, (i) => '${i + 1}'),
      ...List.generate(26, (i) => String.fromCharCode(97 + i)),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: categorias.length,
      itemBuilder: (context, index) {
        final cat = categorias[index];
        return InkWell(
          onTap: () => _abrirCatalogo(cat),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                cat.toUpperCase(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _abrirCatalogo(String letra) async {
    final bool yaEnCache = RecetaService.isLetraCached(letra);
    if (!yaEnCache) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) =>
            Center(child: CircularProgressIndicator(color: primaryGreen)),
      );
    }
    final recetas = await RecetaService.getPorLetra(letra);
    if (!mounted) return;
    if (!yaEnCache) Navigator.pop(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (_, scrollController) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Categoría ${letra.toUpperCase()}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Expanded(
              child: recetas.isEmpty
                  ? const Center(child: Text("No hay recetas disponibles"))
                  : ListView.separated(
                      controller: scrollController,
                      itemCount: recetas.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) => ListTile(
                        title: Text(recetas[i]['nombre'] ?? "Sin nombre"),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.pop(context);
                          _abrirDetalle(recetas[i]);
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _abrirDetalle(dynamic receta) {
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
  void dispose() {
    pesoController.dispose();
    alturaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),
              Text(
                "¡Hola, ${Session.nombre ?? 'Usuario'}! 👋",
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              Text(
                "Tu Salud Primero",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
              ),
              const SizedBox(height: 25),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: InputField(
                            label: "Peso (kg)",
                            hint: "70",
                            controller: pesoController,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: InputField(
                            label: "Altura (cm)",
                            hint: "175",
                            controller: alturaController,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: calcularIMC,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          "Calcular Mi Estado",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    if (imc != 0) ...[
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Tu IMC",
                                style: TextStyle(color: Colors.grey),
                              ),
                              Text(
                                imc.toStringAsFixed(1),
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                  color: getIMCColor(),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: getIMCColor().withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              estado,
                              style: TextStyle(
                                color: getIMCColor(),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 35),
              const Text(
                "Explorar Categorías",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              _buildCatalogo(),
              const SizedBox(height: 35),
              const Text(
                "Recomendaciones",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              const RecipeCard(
                title: "Ensalada de Quinoa",
                ingredients: "Quinoa, pepino, tomate, limón",
              ),
              const SizedBox(height: 12),
              const RecipeCard(
                title: "Smoothie Antioxidante",
                ingredients: "Arándanos, espinaca, agua de coco",
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }
}

// ── Modal de detalle con botón guardar ────────────────────────────────────────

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
          // ── Handle + header fijo ──────────────────────────────────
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
                    // ── Botón guardar ─────────────────────────────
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
