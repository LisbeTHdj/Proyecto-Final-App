import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';

class AppDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF2E7D32),
                      Color(0xFF4CAF50),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.eco,
                      size: 40,
                      color: Colors.white,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Ministerio de',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'Medio Ambiente',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (auth.isLoggedIn) ...[
                      SizedBox(height: 8),
                      Text(
                        'Bienvenido, ${auth.userName ?? auth.userEmail}',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Menú público
              _buildDrawerItem(
                context,
                Icons.home,
                'Inicio',
                '/home',
              ),
              _buildDrawerItem(
                context,
                Icons.info,
                'Sobre Nosotros',
                '/about-us',
              ),
              _buildDrawerItem(
                context,
                Icons.business,
                'Servicios',
                '/services',
              ),
              _buildDrawerItem(
                context,
                Icons.newspaper,
                'Noticias Ambientales',
                '/news',
              ),
              _buildDrawerItem(
                context,
                Icons.play_circle,
                'Videos Educativos',
                '/videos',
              ),
              _buildDrawerItem(
                context,
                Icons.park,
                'Áreas Protegidas',
                '/protected-areas',
              ),
              _buildDrawerItem(
                context,
                Icons.map,
                'Mapa de Áreas',
                '/areas-map',
              ),
              _buildDrawerItem(
                context,
                Icons.eco,
                'Medidas Ambientales',
                '/environmental-measures',
              ),
              _buildDrawerItem(
                context,
                Icons.group,
                'Equipo del Ministerio',
                '/team',
              ),
              _buildDrawerItem(
                context,
                Icons.volunteer_activism,
                'Voluntariado',
                '/volunteer',
              ),

              // Menú para usuarios logueados
              if (auth.isLoggedIn) ...[
                Divider(),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'Área Privada',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ),
                _buildDrawerItem(
                  context,
                  Icons.gavel,
                  'Normativas Ambientales',
                  '/regulations',
                ),
                _buildDrawerItem(
                  context,
                  Icons.report_problem,
                  'Reportar Daño Ambiental',
                  '/report-damage',
                ),
                _buildDrawerItem(
                  context,
                  Icons.list_alt,
                  'Mis Reportes',
                  '/my-reports',
                ),
                _buildDrawerItem(
                  context,
                  Icons.map_outlined,
                  'Mapa de Reportes',
                  '/reports-map',
                ),
                _buildDrawerItem(
                  context,
                  Icons.lock,
                  'Cambiar Contraseña',
                  '/change-password',
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.logout, color: Colors.red),
                  title: Text('Cerrar Sesión'),
                  onTap: () {
                    Navigator.pop(context);
                    auth.logout();
                    context.go('/home');
                  },
                ),
              ] else ...[
                Divider(),
                ListTile(
                  leading: Icon(Icons.login, color: Color(0xFF2E7D32)),
                  title: Text('Iniciar Sesión'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/login');
                  },
                ),
              ],

              Divider(),
              _buildDrawerItem(
                context,
                Icons.code,
                'Acerca del Desarrollo',
                '/about-dev',
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context,
    IconData icon,
    String title,
    String route,
  ) {
    return ListTile(
      leading: Icon(icon, color: Color(0xFF2E7D32)),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        context.go(route);
      },
    );
  }
}