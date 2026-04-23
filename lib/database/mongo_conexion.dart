import 'package:mongo_dart/mongo_dart.dart';

class MongoService {
  static Db? db;

  static Future<void> conectar() async {
    db = await Db.create(
      "mongodb+srv://jael:dicaprio001@cluster0.wths4k5.mongodb.net/nutrifit?retryWrites=true&w=majority&appName=Cluster0",
    );

    await db!.open();

    print("Conectado a MongoDB Atlas");
  }

  // 📂 Colecciones
  static DbCollection get usuarios => db!.collection('usuarios');
  static DbCollection get lugares => db!.collection('favoritos');
}
