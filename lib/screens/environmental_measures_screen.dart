import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/api_provider.dart';
import '../widgets/app_drawer.dart';

class EnvironmentalMeasuresScreen extends StatefulWidget {
  @override
  _EnvironmentalMeasuresScreenState createState() => _EnvironmentalMeasuresScreenState();
}

class _EnvironmentalMeasuresScreenState extends State<EnvironmentalMeasuresScreen> {
  List<dynamic> measures = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMeasures();
  }

  Future<void> _loadMeasures() async {
    final apiProvider = Provider.of<ApiProvider>(context, listen: false);
    final result = await apiProvider.getEnvironmentalMeasures();
    
    setState(() {
      measures = result;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Medidas Ambientales'),
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      drawer: AppDrawer(),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadMeasures,
              child: measures.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.eco, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No hay medidas disponibles', style: TextStyle(fontSize: 18, color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: measures.length,
                      itemBuilder: (context, index) {
                        final measure = measures[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: 16),
                          child: ListTile(
                            leading: Icon(Icons.eco, color: Color(0xFF2E7D32)),
                            title: Text(measure['titulo'] ?? 'Medida'),
                            subtitle: Text(measure['descripcion'] ?? ''),
                            onTap: () => _showMeasureDetails(measure),
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  void _showMeasureDetails(Map<String, dynamic> measure) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(measure['titulo'] ?? 'Medida'),
        content: Text(measure['descripcion'] ?? 'Sin descripción'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}