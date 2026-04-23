import 'package:flutter/material.dart';
import 'package:mongo_dart/mongo_dart.dart' show ObjectId, modify, where;
import '../database/mongo_conexion.dart';
import '../database/sesion.dart';
import '../database/favoritos.dart';
import '../widgets/bottom_nav.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _passwordController = TextEditingController();

  static const Color _green = Color(0xFF4CAF50);
  static const Color _greenLight = Color(0xFFE8F5E9);
  static const Color _greenDark = Color(0xFF388E3C);
  static const Color _darkText = Color(0xFF2D3142);
  static const Color _errorRed = Color(0xFFE53935);

  bool _obscurePassword = true;
  bool _guardandoPerfil = false;
  bool _editando = false;

  List<Map> _favoritos = [];
  bool _cargandoFavoritos = true;
  Set<String> _eliminando = {};

  @override
  void initState() {
    super.initState();
    _nombreController.text = Session.nombre ?? '';
    _correoController.text = Session.correo ?? '';
    _cargarFavoritos();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ── Favoritos ────────────────────────────────────────────────────────────

  Future<void> _cargarFavoritos() async {
    setState(() => _cargandoFavoritos = true);
    try {
      final cursor = MongoService.lugares.find({'idUsuario': Session.userId});
      final lista = await cursor.toList();
      if (mounted) {
        setState(() {
          _favoritos = lista.cast<Map>();
          _cargandoFavoritos = false;
        });
      }
    } catch (e) {
      debugPrint('Error al cargar favoritos: $e');
      if (mounted) setState(() => _cargandoFavoritos = false);
    }
  }

  Future<void> _eliminarFavorito(Map favorito) async {
    final nombre = favorito['nombre'] as String? ?? '';
    setState(() => _eliminando.add(nombre));

    await FavoritosService.eliminar(nombre);

    if (mounted) {
      setState(() {
        _favoritos.removeWhere((f) => f['nombre'] == nombre);
        _eliminando.remove(nombre);
      });
      _mostrarSnack("Eliminado de favoritos");
    }
  }

  // ── Edición de perfil ────────────────────────────────────────────────────

  Future<void> _guardarPerfil() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardandoPerfil = true);

    try {
      // Verificar correo duplicado si cambió
      final correoActual = Session.correo ?? '';
      final correoNuevo = _correoController.text.trim().toLowerCase();
      if (correoNuevo != correoActual) {
        final existente = await MongoService.usuarios.findOne({
          'correo': correoNuevo,
        });
        if (existente != null) {
          _mostrarSnack("Ese correo ya está en uso.", esError: true);
          setState(() => _guardandoPerfil = false);
          return;
        }
      }

      // modify builder evita problemas con el operador $set en mongo_dart
      var modifier = modify
          .set('nombre', _nombreController.text.trim())
          .set('correo', _correoController.text.trim().toLowerCase());

      if (_passwordController.text.isNotEmpty) {
        modifier = modifier.set('contraseña', _passwordController.text);
      }

      await MongoService.usuarios.updateOne(
        where.id(ObjectId.fromHexString(Session.userId!)),
        modifier,
      );

      // Actualizar sesión local
      Session.setUser(
        id: Session.userId!,
        userNombre: _nombreController.text.trim(),
        userCorreo: _correoController.text.trim().toLowerCase(),
      );

      _passwordController.clear();
      setState(() {
        _guardandoPerfil = false;
        _editando = false;
      });
      _mostrarSnack("Perfil actualizado correctamente ✓");
    } catch (e) {
      debugPrint('Error al guardar perfil: $e');
      _mostrarSnack("Error al guardar. Intenta de nuevo.", esError: true);
      setState(() => _guardandoPerfil = false);
    }
  }

  void _mostrarSnack(String msg, {bool esError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w500)),
        backgroundColor: esError ? _errorRed : _green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBF7),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 28),
                    _buildHeader(),
                    const SizedBox(height: 28),
                    _buildPerfilCard(),
                    const SizedBox(height: 32),
                    _buildFavoritosSection(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }

  // ── Header ───────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    final inicial = (Session.nombre ?? 'U')[0].toUpperCase();
    return Row(
      children: [
        // Avatar con inicial
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: _green,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _green.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              inicial,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Session.nombre ?? 'Usuario',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _darkText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                Session.correo ?? '',
                style: TextStyle(fontSize: 13, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
        // Botón editar / cancelar
        GestureDetector(
          onTap: () {
            setState(() {
              _editando = !_editando;
              if (!_editando) {
                // Restaurar valores al cancelar
                _nombreController.text = Session.nombre ?? '';
                _correoController.text = Session.correo ?? '';
                _passwordController.clear();
              }
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: _editando ? Colors.grey[100] : _greenLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _editando ? "Cancelar" : "Editar",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _editando ? Colors.grey[600] : _greenDark,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Tarjeta de perfil ─────────────────────────────────────────────────────

  Widget _buildPerfilCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.manage_accounts_rounded,
                  color: _green,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  "Información personal",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _buildLabel("Nombre"),
            const SizedBox(height: 8),
            _buildField(
              controller: _nombreController,
              hint: "Tu nombre completo",
              icon: Icons.person_outline_rounded,
              enabled: _editando,
              validator: (v) {
                if (!_editando) return null;
                if (v == null || v.trim().length < 3) {
                  return "Mínimo 3 caracteres";
                }
                return null;
              },
            ),

            const SizedBox(height: 16),
            _buildLabel("Correo"),
            const SizedBox(height: 8),
            _buildField(
              controller: _correoController,
              hint: "tu@correo.com",
              icon: Icons.mail_outline_rounded,
              enabled: _editando,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (!_editando) return null;
                final reg = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$');
                if (v == null || !reg.hasMatch(v.trim())) {
                  return "Correo no válido";
                }
                return null;
              },
            ),

            if (_editando) ...[
              const SizedBox(height: 16),
              _buildLabel("Nueva contraseña (opcional)"),
              const SizedBox(height: 8),
              _buildField(
                controller: _passwordController,
                hint: "Dejar vacío para no cambiar",
                icon: Icons.lock_outline_rounded,
                enabled: true,
                obscure: _obscurePassword,
                toggleObscure: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                validator: (v) {
                  if (v != null && v.isNotEmpty && v.length < 6) {
                    return "Mínimo 6 caracteres";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _guardandoPerfil ? null : _guardarPerfil,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _green.withOpacity(0.6),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _guardandoPerfil
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          "Guardar cambios",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Sección favoritos ─────────────────────────────────────────────────────

  Widget _buildFavoritosSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.bookmark_rounded, color: _green, size: 20),
                const SizedBox(width: 8),
                const Text(
                  "Recetas guardadas",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
              ],
            ),
            if (!_cargandoFavoritos)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _greenLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "${_favoritos.length}",
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _greenDark,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),

        if (_cargandoFavoritos)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(color: _green),
            ),
          )
        else if (_favoritos.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  Icon(
                    Icons.bookmark_border_rounded,
                    size: 48,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Aún no tienes recetas guardadas",
                    style: TextStyle(color: Colors.grey[400], fontSize: 14),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _favoritos.length,
            itemBuilder: (_, i) => _buildFavoritoTile(_favoritos[i]),
          ),
      ],
    );
  }

  Widget _buildFavoritoTile(Map favorito) {
    final nombre = favorito['nombre'] as String? ?? 'Sin nombre';
    final fecha = favorito['guardadoEn'] as String?;
    final eliminando = _eliminando.contains(nombre);

    String fechaFormateada = '';
    if (fecha != null) {
      try {
        final dt = DateTime.parse(fecha);
        fechaFormateada =
            "${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}";
      } catch (_) {}
    }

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
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _greenLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.restaurant_menu_rounded,
            color: _green,
            size: 20,
          ),
        ),
        title: Text(
          nombre,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: _darkText,
          ),
        ),
        subtitle: fechaFormateada.isNotEmpty
            ? Text(
                "Guardado el $fechaFormateada",
                style: TextStyle(fontSize: 11, color: Colors.grey[400]),
              )
            : null,
        trailing: eliminando
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: _green),
              )
            : GestureDetector(
                onTap: () => _confirmarEliminar(favorito),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    "Eliminar",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _errorRed,
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  void _confirmarEliminar(Map favorito) {
    final nombre = favorito['nombre'] as String? ?? '';
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            const Icon(
              Icons.delete_outline_rounded,
              color: _errorRed,
              size: 36,
            ),
            const SizedBox(height: 12),
            const Text(
              "¿Eliminar de favoritos?",
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              nombre,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey[500]),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey[600],
                      side: BorderSide(color: Colors.grey.withOpacity(0.3)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text("Cancelar"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _eliminarFavorito(favorito);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _errorRed,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      "Eliminar",
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ── Helpers UI ────────────────────────────────────────────────────────────

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: _darkText,
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool enabled,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    VoidCallback? toggleObscure,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      enabled: enabled,
      validator: validator,
      style: TextStyle(
        fontSize: 15,
        color: enabled ? _darkText : Colors.grey[500],
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
        prefixIcon: Icon(
          icon,
          color: enabled ? Colors.grey[500] : Colors.grey[350],
          size: 20,
        ),
        suffixIcon: toggleObscure != null
            ? IconButton(
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey[400],
                  size: 20,
                ),
                onPressed: toggleObscure,
              )
            : null,
        filled: true,
        fillColor: enabled ? Colors.white : const Color(0xFFF5F5F5),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withOpacity(0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withOpacity(0.15)),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withOpacity(0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _green, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _errorRed, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _errorRed, width: 1.8),
        ),
        errorStyle: const TextStyle(fontSize: 12, color: _errorRed),
      ),
    );
  }
}
