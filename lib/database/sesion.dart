class Session {
  // 🔥 ID del usuario logueado
  static String? userId;

  // 🔥 (Opcional) otros datos útiles
  static String? nombre;
  static String? correo;

  // ✅ Guardar sesión
  static void setUser({
    required String id,
    String? userNombre,
    String? userCorreo,
  }) {
    userId = id;
    nombre = userNombre;
    correo = userCorreo;
  }

  // 🧹 Limpiar sesión (logout)
  static void clear() {
    userId = null;
    nombre = null;
    correo = null;
  }

  // 🔍 Saber si hay sesión activa
  static bool isLoggedIn() {
    return userId != null;
  }
}
