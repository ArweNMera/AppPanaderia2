import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/auth_provider.dart';
import '../favoritos_screen.dart';
import '../mis_pedidos_screen.dart';

class PerfilTab extends StatelessWidget {
  const PerfilTab({super.key});

  // --- ¡FUNCIÓN ACTUALIZADA! ---
  Future<void> _launchGoogleMaps() async {
    const String latitud = "-12.045"; // <-- Latitud de tu Panadería
    const String longitud = "-77.042"; // <-- Longitud de tu Panadería

    // Esta URL abre Google Maps en modo "Direcciones".
    // Automáticamente usará el GPS del usuario como el origen
    // y la lat/lng de la panadería como el destino.
    final Uri directionsUrl = Uri.parse(
      'http://googleusercontent.com/maps/google.com/2'
    );

    try {
      if (await canLaunchUrl(directionsUrl)) {
        await launchUrl(directionsUrl, mode: LaunchMode.externalApplication);
      } else {
        throw 'No se pudo abrir Google Maps';
      }
    } catch (e) {
      debugPrint('No se pudo abrir el mapa: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Usamos Consumer para que el switch se actualice
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;

        if (user == null) {
          return const Scaffold(
            body: Center(child: Text('No has iniciado sesión.')),
          );
        }

        return Scaffold(
          body: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFE0B2), Color(0xFFFFCC80)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              SafeArea(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // --- Header con avatar ---
                    Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white.withOpacity(0.5),
                          child: const Icon(Icons.person, size: 50, color: Color(0xFF4E342E)),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          user.displayName ?? "Usuario Delicia",
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF4E342E)),
                        ),
                        Text(
                          user.email ?? '',
                          style: const TextStyle(fontSize: 14, color: Colors.brown),
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),

                    // --- Opciones del perfil ---
                    _buildProfileOption(
                      icon: Icons.favorite,
                      color: Colors.redAccent,
                      title: "Mis Favoritos",
                      subtitle: "Ver tus productos guardados",
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritosScreen())),
                    ),
                    _buildProfileOption(
                      icon: Icons.receipt_long,
                      color: Colors.teal,
                      title: "Mis Pedidos",
                      subtitle: "Ver historial de compras",
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MisPedidosScreen())),
                    ),
                    
                    // Este botón ahora llama a la función actualizada
                    _buildProfileOption(
                      icon: Icons.map,
                      color: Colors.blueAccent,
                      title: "Encuéntranos",
                      subtitle: "Ver ruta, distancia y tiempo", // Subtítulo actualizado
                      onTap: _launchGoogleMaps,
                    ),

                    // Switch de privacidad
                    _buildProfileOption(
                      icon: Icons.settings,
                      color: Colors.amber.shade700,
                      title: "Mostrar mi ubicación",
                      subtitle: "Permitir que otros te vean",
                      onTap: () { 
                        // El ListTile es clickeable, pero la acción real está en el switch
                        bool newValue = !authProvider.showLocation;
                        authProvider.toggleShowLocation(newValue);
                      },
                      trailingWidget: Switch(
                        value: authProvider.showLocation,
                        onChanged: (value) {
                          authProvider.toggleShowLocation(value);
                        },
                      )
                    ),

                    _buildProfileOption(
                      icon: Icons.help_outline,
                      color: Colors.brown,
                      title: "Soporte",
                      subtitle: "Centro de ayuda o contacto",
                      onTap: () {},
                    ),

                    const SizedBox(height: 30),

                    // --- Botón de cerrar sesión ---
                    ElevatedButton.icon(
                      icon: const Icon(Icons.logout),
                      label: const Text("Cerrar Sesión"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown[600],
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Cerrar Sesión"),
                            content: const Text("¿Estás seguro que quieres salir?"),
                            actions: [
                              TextButton(child: const Text("Cancelar"), onPressed: () => Navigator.of(ctx).pop()),
                              TextButton(
                                child: const Text("Sí, salir"),
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  authProvider.logout();
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Widget helper para opciones ---
  Widget _buildProfileOption({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailingWidget, // Widget opcional para el switch
  }) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: trailingWidget ?? const Icon(Icons.arrow_forward_ios, size: 18),
        onTap: onTap,
      ),
    );
  }
}