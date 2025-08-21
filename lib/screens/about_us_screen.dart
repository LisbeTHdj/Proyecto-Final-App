import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../widgets/app_drawer.dart';

class AboutUsScreen extends StatefulWidget {
  @override
  _AboutUsScreenState createState() => _AboutUsScreenState();
}

class _AboutUsScreenState extends State<AboutUsScreen> {
  VideoPlayerController? _controller;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  void _initializeVideo() {
    _controller = VideoPlayerController.network(
      'https://www.youtube.com/embed/8yo99_T4QZI?si=LPKSEpHnrSfPOBKC',
    )..initialize().then((_) {
        setState(() {
          _isVideoInitialized = true;
        });
      }).catchError((error) {
        print('Error al cargar video: $error');
      });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sobre Nosotros'),
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      drawer: AppDrawer(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con imagen
            Container(
              height: 200,
              width: double.infinity,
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
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      'https://images.unsplash.com/photo-1569163139394-de44885c3bb4?ixlib=rb-4.0.3&auto=format&fit=crop&w=2000&q=80',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.3),
                          Color(0xFF2E7D32).withOpacity(0.8),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ministerio de Medio Ambiente',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'República Dominicana',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Historia
                  _buildSection(
                    'Nuestra Historia',
                    Icons.history,
                    'El Ministerio de Medio Ambiente y Recursos Naturales fue creado mediante la Ley 64-00, sobre Medio Ambiente y Recursos Naturales, del 18 de agosto del año 2000.\n\nDesde entonces, hemos trabajado incansablemente para proteger, conservar y manejar de manera sostenible los recursos naturales de la República Dominicana, promoviendo el desarrollo sostenible y la calidad de vida de todos los dominicanos.',
                  ),

                  SizedBox(height: 30),

                  // Video institucional
                  _buildVideoSection(),

                  SizedBox(height: 30),

                  // Misión
                  _buildSection(
                    'Nuestra Misión',
                    Icons.flag,
                    'Formular, normar, dirigir, ejecutar, supervisar, fiscalizar y evaluar las políticas, estrategias, planes, programas, proyectos y acciones, relacionadas con el medio ambiente y los recursos naturales del país, para asegurar su conservación, preservación, mejoramiento y restauración, en beneficio de la calidad de vida de la población.',
                    color: Colors.blue,
                  ),

                  SizedBox(height: 30),

                  // Visión
                  _buildSection(
                    'Nuestra Visión',
                    Icons.visibility,
                    'Ser la institución rectora del Sistema Nacional de Gestión del Medio Ambiente y los Recursos Naturales, reconocida por su liderazgo, excelencia y eficiencia en la gestión ambiental, que garantice un desarrollo sostenible y una mejor calidad de vida para las presentes y futuras generaciones.',
                    color: Colors.green,
                  ),

                  SizedBox(height: 30),

                  // Valores
                  _buildSection(
                    'Nuestros Valores',
                    Icons.favorite,
                    '• Transparencia y honestidad en todas nuestras acciones\n• Responsabilidad ambiental y social\n• Innovación y excelencia en el servicio\n• Participación ciudadana y trabajo en equipo\n• Respeto por la biodiversidad y los ecosistemas\n• Compromiso con las futuras generaciones',
                    color: Colors.orange,
                  ),

                  SizedBox(height: 30),

                  // Logros destacados
                  _buildAchievementsSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, String content, {Color? color}) {
    final sectionColor = color ?? Color(0xFF2E7D32);
    
    return Container(
      decoration: BoxDecoration(
        color: sectionColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: sectionColor.withOpacity(0.2)),
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: sectionColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: sectionColor,
                  size: 24,
                ),
              ),
              SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: sectionColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            content,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade700,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.play_circle_filled,
                  color: Colors.red,
                  size: 24,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Video Institucional',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          
          if (_isVideoInitialized && _controller != null)
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.black,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  children: [
                    VideoPlayer(_controller!),
                    Positioned.fill(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              if (_controller!.value.isPlaying) {
                                _controller!.pause();
                              } else {
                                _controller!.play();
                              }
                            });
                          },
                          child: Center(
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _controller!.value.isPlaying
                                    ? Icons.pause
                                    : Icons.play_arrow,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 10),
                    Text(
                      'Cargando video...',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          
          SizedBox(height: 12),
          Text(
            'Conoce más sobre nuestro trabajo y compromiso con el medio ambiente de República Dominicana.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.purple.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.shade200),
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.star,
                  color: Colors.purple,
                  size: 24,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Logros Destacados',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          
          _buildAchievementItem(
            '15+',
            'Áreas Protegidas',
            'Parques nacionales y reservas bajo nuestra protección',
          ),
          
          _buildAchievementItem(
            '1M+',
            'Hectáreas Conservadas',
            'De ecosistemas protegidos en todo el territorio nacional',
          ),
          
          _buildAchievementItem(
            '500+',
            'Especies Protegidas',
            'Flora y fauna endémica bajo programas de conservación',
          ),
          
          _buildAchievementItem(
            '20+',
            'Años de Experiencia',
            'Liderando la gestión ambiental en República Dominicana',
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementItem(String number, String title, String description) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple.shade800,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}