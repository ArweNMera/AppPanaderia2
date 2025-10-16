import 'package:flutter/widgets.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';

// --- CONFIGURACIÓN DE FIREBASE ---
const firebaseOptions = FirebaseOptions(
  apiKey: "AIzaSyCLYEsOrxYNAI4olKbhldAp4YafIdn9fOI",
  appId: "1:1030135158857:android:89fff9fdb8b09054e68798",
  messagingSenderId: "1030135158857",
  projectId: "pandelicia-bc9c8",
  storageBucket: "pandelicia-bc9c8.appspot.com",
);

// --- PASO IMPORTANTE: PEGA TUS ENLACES DE GOOGLE DRIVE AQUÍ ---
// Reemplaza estos enlaces de ejemplo con los tuyos. 
// Asegúrate de que cada enlace esté entre comillas "" y separado por una coma.
final List<String> googleDriveImageLinks = [
  "https://drive.google.com/file/d/1qHZZst_3_Xv9w32IHMIsoSiH1VsiJ-8o/view?usp=sharing",
  "https://drive.google.com/file/d/1cMfOLzHTYyDh8nOed-BPoWqas3MXulAJ/view?usp=sharing",
  // ... Pega aquí los enlaces para tus 50 imágenes
];

// --- LISTA DE PRODUCTOS DE EJEMPLO (la misma de antes) ---
final List<Map<String, dynamic>> productosDeEjemplo = [
  {"nombre": "Pan de Campaña", "descripcion": "Clásico pan de masa madre con corteza crujiente."},
  {"nombre": "Baguette Parisina", "descripcion": "Larga y delgada, ideal para bocadillos o para acompañar comidas."},
  {"nombre": "Croissant de Mantequilla", "descripcion": "Hojaldrado y ligero, perfecto para el desayuno."},
  {"nombre": "Pan de Centeno", "descripcion": "Sabor intenso y profundo, rico en fibra."},
  {"nombre": "Focaccia de Romero", "descripcion": "Pan plano italiano cubierto con aceite de oliva y romero fresco."},
  {"nombre": "Pan de Molde Integral", "descripcion": "Suave y nutritivo, perfecto para sándwiches saludables."},
  {"nombre": "Chabata (Ciabatta)", "descripcion": "Corteza rústica y miga muy alveolada, ideal para tostar."},
  {"nombre": "Pain au Chocolat", "descripcion": "Delicioso hoaldre relleno de dos barras de chocolate negro."},
  {"nombre": "Pan de Maíz (Broa)", "descripcion": "Un pan denso y ligeramente dulce, tradicionalmente rústico."},
  {"nombre": "Rosca de Reyes", "descripcion": "Pan dulce tradicional decorado con frutas confitadas."},
  {"nombre": "Pan de Ajo y Hierbas", "descripcion": "Suave y aromático, el acompañante perfecto para pastas."},
  {"nombre": "Muffin de Arándanos", "descripcion": "Tierno y jugoso, cargado de arándanos frescos."},
  {"nombre": "Dona Glaseada", "descripcion": "El clásico anillo de masa frita con un glaseado dulce."},
  {"nombre": "Pan de Hamburguesa Brioche", "descripcion": "Suave, mantecoso y ligeramente dulce para tus mejores hamburguesas."},
  {"nombre": "Pretzel Salado", "descripcion": "El snack perfecto, con su característica forma y cristales de sal."},
  {"nombre": "Pan de Muerto", "descripcion": "Tradicional pan mexicano para el Día de Muertos, suave y azucarado."},
  {"nombre": "Galleta con Chips de Chocolate", "descripcion": "La galleta perfecta: crujiente por fuera, tierna por dentro."},
  {"nombre": "Pan de Plátano", "descripcion": "Húmedo y dulce, una excelente manera de usar plátanos maduros."},
  {"nombre": "Stollen Navideño", "descripcion": "Pan alemán con frutas confitadas, frutos secos y mazapán."},
  {"nombre": "Pan de Calabaza", "descripcion": "Esponjoso y especiado, con el sabor del otoño."},
  {"nombre": "Torta de Zanahoria", "descripcion": "Pastel húmedo con zanahoria rallada y un glaseado de queso crema."},
  {"nombre": "Pan de Aceitunas", "descripcion": "Miga suave salpicada de aceitunas negras y verdes."},
  {"nombre": "Ensaimada Mallorquina", "descripcion": "Dulce espiral de masa hojaldrada, originaria de Mallorca."},
  {"nombre": "Pan Siciliano", "descripcion": "Cubierto de semillas de sésamo, con una miga dorada y sabrosa."},
  {"nombre": "Bagel con Semillas de Amapola", "descripcion": "Denso y masticable, perfecto para tostar y rellenar."},
  {"nombre": "Pan de Patata", "descripcion": "Increíblemente suave y tierno gracias al puré de patata en la masa."},
  {"nombre": "Cinnamon Roll (Rollo de Canela)", "descripcion": "Rollo de masa dulce con canela y un glaseado cremoso."},
  {"nombre": "Pan Pita", "descripcion": "Pan plano y hueco, ideal para rellenar o para dipear."},
  {"nombre": "Gressini (Palitos de Pan)", "descripcion": "Finos y crujientes, perfectos como aperitivo."},
  {"nombre": "Pan de Nuez y Pasas", "descripcion": "Una combinación clásica que nunca falla, ideal con quesos."},
  {"nombre": "Madeleines (Magdalenas Francesas)", "descripcion": "Pequeños bizcochos con forma de concha, ligeros y esponjosos."},
  {"nombre": "Pan de Cerveza", "descripcion": "Fácil de hacer y con un sabor profundo y malteado."},
  {"nombre": "Bizcocho de Limón y Amapola", "descripcion": "Refrescante y aromático, con un glaseado de limón."},
  {"nombre": "Panettone", "descripcion": "Clásico pan dulce italiano de Navidad, con frutas y pasas."},
  {"nombre": "Chapla", "descripcion": "Pan tradicional peruano, plano y crujiente."},
  {"nombre": "Pan Francés", "descripcion": "Pan de batalla, ideal para el día a día."},
  {"nombre": "Pan de Yema", "descripcion": "Dulce y suave, un clásico de la panadería peruana."},
  {"nombre": "Torta de Chocolate", "descripcion": "Intensa y húmeda, el sueño de todo amante del chocolate."},
  {"nombre": "Keke de Vainilla", "descripcion": "El bizcocho casero por excelencia, simple y delicioso."},
  {"nombre": "Alfajor de Maicena", "descripcion": "Dos galletas suaves unidas por manjar blanco y cubiertas de coco."},
  {"nombre": "Pionono", "descripcion": "Brazo de gitano relleno de manjar blanco."},
  {"nombre": "Cheesecake de Fresa", "descripcion": "Cremoso pastel de queso sobre una base de galleta, con mermelada de fresa."},
  {"nombre": "Pan de Trigo Sarraceno", "descripcion": "Opción sin gluten con un sabor a nuez muy característico."},
  {"nombre": "Pan Árabe", "descripcion": "Fino y versátil, similar al pan de pita."},
  {"nombre": "Strudel de Manzana", "descripcion": "Pastel de hojaldre relleno de manzana, canela y pasas."},
  {"nombre": "Brownie de Chocolate Intenso", "descripcion": "Denso, chocolatoso y con una capa superior crujiente."},
  {"nombre": "Pan de Anís", "descripcion": "Con el inconfundible aroma y sabor del anís."},
  {"nombre": "Empanada de Carne", "descripcion": "Deliciosa masa rellena de un guiso de carne jugoso."},
  {"nombre": "Volovanes Rellenos", "descripcion": "Cilindros de hojaldre perfectos para rellenar con preparaciones saladas."},
  {"nombre": "Tostada Francesa Brioche", "descripcion": "Rebanadas de brioche empapadas y doradas, un lujo de desayuno."}
];

// --- FUNCIÓN PRINCIPAL DEL SCRIPT ---
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  
  if (googleDriveImageLinks.isEmpty || googleDriveImageLinks.first.contains("URL_DE_TU_IMAGEN")) {
      print("*****************************************************************");
      print("¡ATENCIÓN! Aún no has agregado tus enlaces de Google Drive.");
      print("Abre el archivo lib/firestore_seeder.dart y pega tus enlaces.");
      print("*****************************************************************");
      return;
  }
  
  print('Conectado a Firebase. Procediendo a poblar la base de datos con tus imágenes...');
  
  await poblarFirestore();
  
  print('¡Proceso completado! Se han agregado 50 productos a Firestore.');
}

// --- LÓGICA PARA AGREGAR LOS DATOS ---
Future<void> poblarFirestore() async {
  final firestore = FirebaseFirestore.instance;
  final collection = firestore.collection('productos');
  final random = Random();

  for (int i = 0; i < productosDeEjemplo.length; i++) {
    final productoData = productosDeEjemplo[i];
    final precio = 5 + random.nextDouble() * 20;

    // --- CAMBIO PRINCIPAL: USAMOS TUS IMÁGENES ---
    // El script asignará una imagen de tu lista a cada producto.
    // Si tienes menos imágenes que productos, las imágenes se repetirán.
    final imageUrl = googleDriveImageLinks[i % googleDriveImageLinks.length];

    final nuevoProducto = {
      'nombre': productoData['nombre'],
      'descripcion': productoData['descripcion'],
      'precio': double.parse(precio.toStringAsFixed(2)),
      'imageUrl': imageUrl,
    };

    try {
      await collection.add(nuevoProducto);
      print('Producto agregado: ${nuevoProducto['nombre']} con imagen de tu Drive.');
    } catch (e) {
      print('Error al agregar el producto ${nuevoProducto['nombre']}: $e');
    }
  }
}

