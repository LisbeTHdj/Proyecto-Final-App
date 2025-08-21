import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../providers/api_provider.dart';
import '../widgets/app_drawer.dart';

class AreasMapScreen extends StatefulWidget {
  @override
  _AreasMapScreenState createState() => _AreasMapScreenState();
}

class _AreasMapScreenState extends State<AreasMapScreen> {
  GoogleMapController? _controller;
  List<dynamic> areas = [];
  Set<Marker> _markers = {};
  bool isLoading = true;
  String? selectedFilter;

  // Coordenadas centradas en República Dominicana
  static const LatLng _dominicanRepublic = LatLng(18.7357, -70.1627);

  final List<String> _filterOptions = [
    'parque_nacional',
    'reserva_cientifica',
    'monumento_natural',
    'refugio_vida_silvestre'
  ];

  final Map<String, String> _filterLabels = {
    'parque_nacional': 'Parques Nacionales',
    'reserva_cientifica': 'Reservas Científicas',
    'monumento_natural': 'Monumentos Naturales',
    'refugio_vida_silvestre': 'Refugios de Vida Silvestre'
  };

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  Future<void> _loadAreas([String? tipoFiltro]) async {
    setState(() {
      isLoading = true;
    });

    final apiProvider = Provider.of<ApiProvider>(context, listen: false);
    final result = await apiProvider.getProtectedAreas(tipo: tipoFiltro);
    
    setState(() {
      areas = result;
      _createMarkers();
      isLoading = false;
    });
  }

  void _createMarkers() {
    _markers.clear();
    
    for (int i = 0; i < areas.length; i++) {
      final area = areas[i];
      
      // Usar las coordenadas reales de la API
      if (area['latitud'] != null && area['longitud'] != null) {
        try {
          double lat = double.parse(area['latitud'].toString());
          double lng = double.parse(area['longitud'].toString());
          
          // Validar que las coordenadas estén en un rango razonable para RD
          if (lat >= 17.0 && lat <= 20.0 && lng >= -72.0 && lng <= -68.0) {
            _markers.add(
              Marker(
                markerId: MarkerId('area_${area['id'] ?? i}'),
                position: LatLng(lat, lng),
                infoWindow: InfoWindow(
                  title: area['nombre'] ?? 'Área Protegida',
                  snippet: _getTypeDisplayName(area['tipo']) ?? '',
                  onTap: () => _showAreaDetails(area),
                ),
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  _getMarkerColor(area['tipo']),
                ),
                onTap: () => _showAreaDetails(area),
              ),
            );
          }
        } catch (e) {
          print('Error parseando coordenadas para ${area['nombre']}: $e');
        }
      }
    }
    
    // Si tenemos marcadores, ajustar la cámara para mostrarlos todos
    if (_markers.isNotEmpty && _controller != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fitMarkersInView();
      });
    }
  }

  String? _getTypeDisplayName(String? tipo) {
    switch (tipo?.toLowerCase()) {
      case 'parque_nacional':
        return 'Parque Nacional';
      case 'reserva_cientifica':
        return 'Reserva Científica';
      case 'monumento_natural':
        return 'Monumento Natural';
      case 'refugio_vida_silvestre':
        return 'Refugio de Vida Silvestre';
      default:
        return tipo;
    }
  }

  double _getMarkerColor(String? tipo) {
    switch (tipo?.toLowerCase()) {
      case 'parque_nacional':
        return BitmapDescriptor.hueGreen;
      case 'reserva_cientifica':
        return BitmapDescriptor.hueBlue;
      case 'monumento_natural':
        return BitmapDescriptor.hueOrange;
      case 'refugio_vida_silvestre':
        return BitmapDescriptor.hueMagenta;
      default:
        return BitmapDescriptor.hueRed;
    }
  }

  void _fitMarkersInView() {
    if (_markers.isEmpty || _controller == null) return;

    double minLat = _markers.first.position.latitude;
    double maxLat = _markers.first.position.latitude;
    double minLng = _markers.first.position.longitude;
    double maxLng = _markers.first.position.longitude;

    for (Marker marker in _markers) {
      minLat = minLat < marker.position.latitude ? minLat : marker.position.latitude;
      maxLat = maxLat > marker.position.latitude ? maxLat : marker.position.latitude;
      minLng = minLng < marker.position.longitude ? minLng : marker.position.longitude;
      maxLng = maxLng > marker.position.longitude ? maxLng : marker.position.longitude;
    }

    // Agregar padding a los bounds
    double latPadding = (maxLat - minLat) * 0.1;
    double lngPadding = (maxLng - minLng) * 0.1;

    _controller?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat - latPadding, minLng - lngPadding),
          northeast: LatLng(maxLat + latPadding, maxLng + lngPadding),
        ),
        100.0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mapa de Áreas Protegidas'),
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.filter_list),
            tooltip: 'Filtrar por tipo',
            onSelected: (String value) {
              setState(() {
                selectedFilter = value == 'todos' ? null : value;
              });
              _loadAreas(selectedFilter);
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'todos',
                child: Text('Todas las áreas'),
              ),
              ..._filterOptions.map((String option) {
                return PopupMenuItem<String>(
                  value: option,
                  child: Text(_filterLabels[option] ?? option),
                );
              }).toList(),
            ],
          ),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () => _loadAreas(selectedFilter),
            tooltip: 'Actualizar',
          ),
          IconButton(
            icon: Icon(Icons.list),
            onPressed: () => Navigator.pushNamed(context, '/protected-areas'),
            tooltip: 'Ver lista',
          ),
        ],
      ),
      drawer: AppDrawer(),
      body: isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2E7D32)),
                  ),
                  SizedBox(height: 16),
                  Text('Cargando áreas protegidas...'),
                ],
              ),
            )
          : Column(
              children: [
                // Información de filtro actual
                if (selectedFilter != null)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12),
                    color: Color(0xFF2E7D32).withOpacity(0.1),
                    child: Row(
                      children: [
                        Icon(Icons.filter_list, size: 16, color: Color(0xFF2E7D32)),
                        SizedBox(width: 8),
                        Text(
                          'Mostrando: ${_filterLabels[selectedFilter]}',
                          style: TextStyle(
                            color: Color(0xFF2E7D32),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Spacer(),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedFilter = null;
                            });
                            _loadAreas();
                          },
                          child: Text(
                            'Ver todas',
                            style: TextStyle(
                              color: Color(0xFF2E7D32),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                
                // Contador de áreas
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: Colors.grey.shade100,
                  child: Text(
                    '${areas.length} áreas protegidas encontradas',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
                
                // Mapa
                Expanded(
                  child: _markers.isEmpty
                      ? _buildNoDataView()
                      : GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: _dominicanRepublic,
                            zoom: 8.0,
                          ),
                          markers: _markers,
                          onMapCreated: (GoogleMapController controller) {
                            _controller = controller;
                            if (_markers.isNotEmpty) {
                              // Esperar un momento para que el mapa se inicialice
                              Future.delayed(Duration(milliseconds: 1000), () {
                                _fitMarkersInView();
                              });
                            }
                          },
                          mapType: MapType.normal,
                          myLocationEnabled: false,
                          myLocationButtonEnabled: false,
                          zoomControlsEnabled: true,
                          compassEnabled: true,
                          mapToolbarEnabled: true,
                        ),
                ),
                
                // Leyenda
                if (_markers.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          spreadRadius: 1,
                          blurRadius: 3,
                          offset: Offset(0, -1),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Leyenda:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 8),
                        Wrap(
                          spacing: 16,
                          runSpacing: 4,
                          children: [
                            _buildLegendItem(Colors.green, 'Parque Nacional'),
                            _buildLegendItem(Colors.blue, 'Reserva Científica'),
                            _buildLegendItem(Colors.orange, 'Monumento Natural'),
                            _buildLegendItem(Colors.purple, 'Refugio Vida Silvestre'),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
      floatingActionButton: _markers.isNotEmpty
          ? FloatingActionButton(
              onPressed: _centerMap,
              backgroundColor: Color(0xFF2E7D32),
              child: Icon(Icons.center_focus_strong),
              tooltip: 'Centrar mapa',
            )
          : null,
    );
  }

  Widget _buildNoDataView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.map_outlined, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No hay áreas para mostrar',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            areas.isEmpty 
                ? 'No se encontraron áreas protegidas'
                : 'Las áreas encontradas no tienen coordenadas válidas',
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/protected-areas'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF2E7D32),
              foregroundColor: Colors.white,
            ),
            child: Text('Ver Lista de Áreas'),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  void _centerMap() {
    if (_markers.isNotEmpty) {
      _fitMarkersInView();
    } else {
      _controller?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: _dominicanRepublic,
            zoom: 8.0,
          ),
        ),
      );
    }
  }

  void _showAreaDetails(Map<String, dynamic> area) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 5,
              margin: EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (area['tipo'] != null)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Color(0xFF2E7D32).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          _getTypeDisplayName(area['tipo']) ?? area['tipo'],
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF2E7D32),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    
                    SizedBox(height: 16),
                    
                    Text(
                      area['nombre'] ?? 'Área sin nombre',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                    
                    SizedBox(height: 16),
                    
                    if (area['ubicacion'] != null) ...[
                      Row(
                        children: [
                          Icon(Icons.location_on, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              area['ubicacion'],
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                    ],
                    
                    if (area['superficie'] != null) ...[
                      Row(
                        children: [
                          Icon(Icons.straighten, color: Colors.blue, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Superficie: ${area['superficie']}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                    ],
                    
                    // Mostrar coordenadas
                    if (area['latitud'] != null && area['longitud'] != null) ...[
                      Row(
                        children: [
                          Icon(Icons.my_location, color: Colors.green, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Coordenadas: ${area['latitud']}, ${area['longitud']}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                    ],
                    
                    if (area['descripcion'] != null) ...[
                      Text(
                        'Descripción',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        area['descripcion'],
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                          height: 1.5,
                        ),
                      ),
                    ],
                    
                    // Mostrar imagen si está disponible
                    if (area['imagen'] != null && area['imagen'].isNotEmpty) ...[
                      SizedBox(height: 16),
                      Text(
                        'Imagen',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          area['imagen'],
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: double.infinity,
                              height: 200,
                              color: Colors.grey.shade200,
                              child: Center(
                                child: Text('Imagen no disponible'),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}