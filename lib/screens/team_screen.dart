import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/api_provider.dart';
import '../widgets/app_drawer.dart';

class TeamScreen extends StatefulWidget {
  @override
  _TeamScreenState createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  List<dynamic> team = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTeam();
  }

  Future<void> _loadTeam() async {
    final apiProvider = Provider.of<ApiProvider>(context, listen: false);
    final result = await apiProvider.getTeam();
    
    setState(() {
      team = result;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Equipo del Ministerio'),
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      drawer: AppDrawer(),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadTeam,
              child: team.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.group, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No hay información del equipo', style: TextStyle(fontSize: 18, color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: team.length,
                      itemBuilder: (context, index) {
                        final member = team[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: 16),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Color(0xFF2E7D32),
                              child: Icon(Icons.person, color: Colors.white),
                            ),
                            title: Text(member['nombre'] ?? 'Miembro del equipo'),
                            subtitle: Text(member['cargo'] ?? 'Cargo no especificado'),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}