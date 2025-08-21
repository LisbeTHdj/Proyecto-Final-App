import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/api_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_drawer.dart';

class RegulationsScreen extends StatefulWidget {
  @override
  _RegulationsScreenState createState() => _RegulationsScreenState();
}

class _RegulationsScreenState extends State<RegulationsScreen> {
  List<dynamic> regulations = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRegulations();
  }

  Future<void> _loadRegulations() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final apiProvider = Provider.of<ApiProvider>(context, listen: false);
    
    final result = await apiProvider.getRegulations(authProvider.userToken!);
    
    setState(() {
      regulations = result;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Normativas Ambientales'),
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      drawer: AppDrawer(),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadRegulations,
              child: regulations.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.gavel, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No hay normativas disponibles', style: TextStyle(fontSize: 18, color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: regulations.length,
                      itemBuilder: (context, index) {
                        final regulation = regulations[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: 16),
                          child: ListTile(
                            leading: Icon(Icons.gavel, color: Color(0xFF2E7D32)),
                            title: Text(regulation['titulo'] ?? 'Normativa'),
                            subtitle: Text(regulation['descripcion'] ?? ''),
                            onTap: () => _showRegulationDetails(regulation),
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  void _showRegulationDetails(Map<String, dynamic> regulation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(regulation['titulo'] ?? 'Normativa'),
        content: Text(regulation['descripcion'] ?? 'Sin descripción'),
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