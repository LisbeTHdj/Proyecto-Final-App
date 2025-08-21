import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../providers/api_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_drawer.dart';

class ReportsMapScreen extends StatefulWidget {
  @override
  _ReportsMapScreenState createState() => _ReportsMapScreenState();
}

class _ReportsMapScreenState extends State<ReportsMapScreen> {
  GoogleMapController? _controller;
  List<dynamic> reports = [];
  Set<Marker> _markers = {};
  bool isLoading = true;

  static const LatLng _domincanRepublic = LatLng(18.7357, -70.1627);

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final apiProvider = Provider.of<ApiProvider>(context, listen: false);
    
    final result = await apiProvider.getMyReports(authProvider.userToken!);
    
    setState(() {
      reports = result;
      _createMarkers();
      isLoading = false;
    });
  }

  void _createMarkers() {
    _markers.clear();
    
    for (int i = 0; i < reports.length; i++) {
      final report = reports[i];
      
      if (report['latitud'] != null && report['longitud'] != null) {
        _markers.add(
          Marker(
            markerId: MarkerId('report_$i'),
            position: LatLng(
              double.parse(report['latitud'].toString()),
              double.parse(report['longitud'].toString()),
            ),
            infoWindow: InfoWindow(
              title: report['titulo'] ?? 'Reporte',
              snippet: report['estado'] ?? 'Sin estado',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              _getStatusColor(report['estado']),
            ),
          ),
        );
      }
    }
  }

  double _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'pendiente':
        return BitmapDescriptor.hueOrange;
      case 'en revisión':
        return BitmapDescriptor.hueBlue;
      case 'resuelto':
        return BitmapDescriptor.hueGreen;
      case 'rechazado':
        return BitmapDescriptor.hueRed;
      default:
        return BitmapDescriptor.hueViolet;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mapa de Mis Reportes'),
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      drawer: AppDrawer(),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : GoogleMap(
              onMapCreated: (GoogleMapController controller) {
                _controller = controller;
              },
              initialCameraPosition: CameraPosition(
                target: _domincanRepublic,
                zoom: 8.0,
              ),
              markers: _markers,
              myLocationEnabled: true,
            ),
    );
  }
}