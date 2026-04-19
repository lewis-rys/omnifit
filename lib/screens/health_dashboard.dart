import 'package:flutter/material.dart';
import '../widgets/input_field.dart';
import '../widgets/recipe_card.dart';
import '../widgets/bottom_nav.dart';
import '../services/receta_service.dart';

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

  // Colores del tema saludable
  final Color primaryGreen = const Color(0xFF4CAF50);
  final Color accentGreen = const Color(0xFFE8F5E9);
  final Color darkText = const Color(0xFF2D3142);

  void calcularIMC() {
    final peso = double.tryParse(pesoController.text);
    final alturaCm = double.tryParse(alturaController.text);
    if (peso == null || alturaCm == null || alturaCm == 0) return;

    final alturaM = alturaCm / 100;
    final resultado = peso / (alturaM * alturaM);

    setState(() {
      imc = resultado;
      if (resultado < 18.5) {
        estado = "Bajo peso";
      } else if (resultado < 25) {
        estado = "Normal";
      } else if (resultado < 30) {
        estado = "Sobrepeso";
      } else {
        estado = "Obesidad";
      }
    });
  }

  Color getIMCColor() {
    if (imc == 0) return Colors.grey;
    if (imc < 18.5) return Colors.blueAccent;
    if (imc < 25) return Colors.green;
    if (imc < 30) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  // ✅ Catálogo mejorado: Ahora es una cuadrícula (Grid) más visual
  Widget _buildCatalogo() {
    final categorias = [
      ...List.generate(8, (i) => '${i + 1}'),
      ...List.generate(26, (i) => String.fromCharCode(97 + i)),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5, // 5 elementos por fila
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
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          Center(child: CircularProgressIndicator(color: primaryGreen)),
    );

    final recetas = await RecetaService.getPorLetra(letra);
    if (!mounted) return;
    Navigator.pop(context);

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
    final data = receta['data'];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        builder: (_, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
              const SizedBox(height: 20),
              Text(
                receta['nombre'] ?? "Receta",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
              ),
              const SizedBox(height: 20),
              _sectionHeader(Icons.restaurant_menu, "Ingredientes"),
              const SizedBox(height: 10),
              ...(data['ingredients'] as List? ?? []).map(
                (i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        color: primaryGreen,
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
              ...(data['directions'] as List? ?? []).asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: primaryGreen,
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
                "¡Hola! 👋",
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

              // Tarjeta de IMC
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
