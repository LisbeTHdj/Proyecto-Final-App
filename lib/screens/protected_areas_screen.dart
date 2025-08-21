import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/api_provider.dart';
import '../widgets/app_drawer.dart';

class ProtectedAreasScreen extends StatefulWidget {
  @override
  _ProtectedAreasScreenState createState() => _ProtectedAreasScreenState();
}

class _ProtectedAreasScreenState extends State<ProtectedAreasScreen> {
  List<dynamic> areas = [];
  List<dynamic> filteredAreas = [];
  bool isLoading = true;
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAreas();
    _searchController.addListener(_filterAreas);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAreas() async {
    final apiProvider = Provider.of<ApiProvider>(context, listen: false);
    final result = await apiProvider.getProtectedAreas();
    
    setState(() {
      areas = result;
      filteredAreas = result;
      isLoading = false;
    });
  }

  void _filterAreas() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredAreas = areas.where((area) {
        final name = (area['nombre'] ?? '').toLowerCase();
        final type = (area['tipo'] ?? '').toLowerCase();
        final location = (area['ubicacion'] ?? '').toLowerCase();
        return name.contains(query) || type.contains(query) || location.contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Áreas Protegidas'),
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(60),
          child: Padding(
            padding: EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre, tipo o ubicación...',
                prefixIcon: Icon(Icons.search, color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withOpacity(0.2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                hintStyle: TextStyle(color: Colors.white70),
              ),
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      ),
      drawer: AppDrawer(),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAreas,
              child: filteredAreas.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _searchController.text.isNotEmpty 
                                ? Icons.search_off 
                                : Icons.park,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            _searchController.text.isNotEmpty
                                ? 'No se encontraron áreas con ese criterio'
                                : 'No hay áreas protegidas disponibles',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: filteredAreas.length,
                      itemBuilder: (context, index) {
                        final area = filteredAreas[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: 16),
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              _showAreaDetails(area);
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Imagen del área
                                ClipRRect(
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(12),
                                    topRight: Radius.circular(12),
                                  ),
                                  child: Container(
                                    height: 180,
                                    width: double.infinity,
                                    child: area['imagen'] != null
                                        ? CachedNetworkImage(
                                            imageUrl: area['imagen'],
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) => Container(
                                              color: Colors.grey.shade200,
                                              child: Center(
                                                child: CircularProgressIndicator(),
                                              ),
                                            ),
                                            errorWidget: (context, url, error) =>
                                                Container(
                                              color: Colors.green.shade100,
                                              child: Center(
                                                child: Icon(
                                                  Icons.park,
                                                  size: 50,
                                                  color: Colors.green.shade300,
                                                ),
                                              ),
                                            ),
                                          )
                                        : Container(
                                            color: Colors.green.shade100,
                                            child: Center(
                                              child: Icon(
                                                Icons.park,
                                                size: 50,
                                                color: Colors.green.shade300,
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                                
                                Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Tipo de área
                                      if (area['tipo'] != null)
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getTypeColor(area['tipo']).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            area['tipo'],
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: _getTypeColor(area['tipo']),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      
                                      SizedBox(height: 12),
                                      
                                      // Nombre
                                      Text(
                                        area['nombre'] ?? 'Área sin nombre',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF2E7D32),
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      
                                      SizedBox(height: 8),
                                      
                                      // Ubicación
                                      if (area['ubicacion'] != null)
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.location_on,
                                              size: 16,
                                              color: Colors.grey.shade600,
                                            ),
                                            SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                area['ubicacion'],
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.grey.shade600,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      
                                      SizedBox(height: 8),
                                      
                                      // Descripción breve
                                      if (area['descripcion'] != null)
                                        Text(
                                          area['descripcion'],
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey.shade600,
                                            height: 1.4,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      
                                      SizedBox(height: 12),
                                      
                                      // Información adicional
                                      Row(
                                        children: [
                                          if (area['area_km2'] != null) ...[
                                            Icon(
                                              Icons.straighten,
                                              size: 16,
                                              color: Colors.blue,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              '${area['area_km2']} km²',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.blue,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                          Spacer(),
                                          Text(
                                            'Ver detalles',
                                            style: TextStyle(
                                              color: Color(0xFF2E7D32),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          SizedBox(width: 4),
                                          Icon(
                                            Icons.arrow_forward,
                                            size: 16,
                                            color: Color(0xFF2E7D32),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  Color _getTypeColor(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'parque nacional':
        return Colors.green;
      case 'reserva':
      case 'reserva natural':
        return Colors.blue;
      case 'santuario':
        return Colors.purple;
      case 'monumento natural':
        return Colors.orange;
      case 'área protegida':
        return Colors.teal;
      default:
        return Color(0xFF2E7D32);
    }
  }

  void _showAreaDetails(Map<String, dynamic> area) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Imagen principal
                    if (area['imagen'] != null)
                      CachedNetworkImage(
                        imageUrl: area['imagen'],
                        height: 250,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          height: 250,
                          color: Colors.grey.shade200,
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          height: 250,
                          color: Colors.green.shade100,
                          child: Center(
                            child: Icon(
                              Icons.park,
                              size: 80,
                              color: Colors.green.shade300,
                            ),
                          ),
                        ),
                      ),
                    
                    Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tipo y nombre
                          if (area['tipo'] != null)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _getTypeColor(area['tipo']).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Text(
                                area['tipo'],
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _getTypeColor(area['tipo']),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          
                          SizedBox(height: 16),
                          
                          Text(
                            area['nombre'] ?? 'Área sin nombre',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2E7D32),
                              height: 1.3,
                            ),
                          ),
                          
                          SizedBox(height: 16),
                          
                          // Información básica
                          if (area['ubicacion'] != null) ...[
                            _buildInfoRow(
                              Icons.location_on,
                              'Ubicación',
                              area['ubicacion'],
                              Colors.red,
                            ),
                            SizedBox(height: 12),
                          ],
                          
                          if (area['area_km2'] != null) ...[
                            _buildInfoRow(
                              Icons.straighten,
                              'Área',
                              '${area['area_km2']} km²',
                              Colors.blue,
                            ),
                            SizedBox(height: 12),
                          ],
                          
                          if (area['fecha_creacion'] != null) ...[
                            _buildInfoRow(
                              Icons.calendar_today,
                              'Fecha de Creación',
                              area['fecha_creacion'],
                              Colors.purple,
                            ),
                            SizedBox(height: 20),
                          ],
                          
                          // Descripción
                          if (area['descripcion'] != null) ...[
                            Text(
                              'Descripción',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              area['descripcion'],
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade700,
                                height: 1.6,
                              ),
                            ),
                            SizedBox(height: 20),
                          ],
                          
                          // Flora y Fauna
                          if (area['flora'] != null || area['fauna'] != null) ...[
                            Text(
                              'Biodiversidad',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
                              ),
                            ),
                            SizedBox(height: 12),
                            
                            if (area['flora'] != null) ...[
                              Container(
                                padding: EdgeInsets.all(12),
                                margin: EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.green.shade200),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.local_florist, color: Colors.green),
                                        SizedBox(width: 8),
                                        Text(
                                          'Flora',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green.shade800,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      area['flora'],
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            
                            if (area['fauna'] != null) ...[
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.orange.shade200),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.pets, color: Colors.orange),
                                        SizedBox(width: 8),
                                        Text(
                                          'Fauna',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.orange.shade800,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      area['fauna'],
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.orange.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            
                            SizedBox(height: 20),
                          ],
                          
                          // Actividades permitidas
                          if (area['actividades'] != null) ...[
                            Text(
                              'Actividades Permitidas',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
                              ),
                            ),
                            SizedBox(height: 8),
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue.shade200),
                              ),
                              child: Text(
                                area['actividades'],
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}