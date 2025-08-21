import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_drawer.dart';

class VolunteerScreen extends StatefulWidget {
  @override
  _VolunteerScreenState createState() => _VolunteerScreenState();
}

class _VolunteerScreenState extends State<VolunteerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cedulaController = TextEditingController();
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _matriculaController = TextEditingController();
  
  bool _isLoading = false;
  bool _showForm = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _cedulaController.dispose();
    _nombreController.dispose();
    _apellidoController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _matriculaController.dispose();
    super.dispose();
  }

  Future<void> _submitVolunteerRequest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    // Validar que todos los campos requeridos tengan datos
    if (_cedulaController.text.trim().isEmpty ||
        _nombreController.text.trim().isEmpty ||
        _apellidoController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty ||
        _phoneController.text.trim().isEmpty) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Por favor completa todos los campos requeridos'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Preparar los datos asegurando que no haya valores vacíos
    final userData = {
      'cedula': _cedulaController.text.trim(),
      'nombre': _nombreController.text.trim(),
      'apellido': _apellidoController.text.trim(),
      'correo': _emailController.text.trim(),
      'password': _passwordController.text,
      'telefono': _phoneController.text.trim(),
      'matricula': _matriculaController.text.trim().isEmpty 
          ? 'VOL-${DateTime.now().year}-${_cedulaController.text.trim().substring(0, 4)}' 
          : _matriculaController.text.trim(),
    };

    print('Enviando datos: $userData'); // Debug

    try {
      // Intentar directamente con /auth/register que sabemos que existe
      print('=== Registrando con /auth/register ===');
      Map<String, dynamic> result = await authProvider.register(userData);

      setState(() {
        _isLoading = false;
      });

      print('Resultado del registro: $result'); // Debug

      if (result['success'] == true) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text('¡Éxito!'),
              ],
            ),
            content: Text(
              result['message'] ?? 'Tu solicitud para ser voluntario ha sido enviada exitosamente.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _clearForm();
                  setState(() {
                    _showForm = false;
                  });
                },
                child: Text('Entendido'),
              ),
            ],
          ),
        );
      } else {
        // Construir mensaje de error detallado
        String errorMessage = result['message'] ?? 'Error desconocido';
        
        if (result['errors'] != null && result['errors'].isNotEmpty) {
          List<String> errorList = [];
          result['errors'].forEach((key, value) {
            if (value is List) {
              errorList.addAll(value.map((e) => '$key: $e'));
            } else {
              errorList.add('$key: $value');
            }
          });
          if (errorList.isNotEmpty) {
            errorMessage += '\n\nDetalles:\n${errorList.join('\n')}';
          }
        }

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.error, color: Colors.red),
                SizedBox(width: 8),
                Text('Error en el Registro'),
              ],
            ),
            content: SingleChildScrollView(
              child: Text(errorMessage),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Entendido'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      print('Exception en registro: $e'); // Debug
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error inesperado: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 8),
        ),
      );
    }
  }

  void _clearForm() {
    _cedulaController.clear();
    _nombreController.clear();
    _apellidoController.clear();
    _emailController.clear();
    _passwordController.clear();
    _phoneController.clear();
    _matriculaController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Voluntariado'),
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      drawer: AppDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header inspiracional
            Container(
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
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.volunteer_activism,
                    size: 80,
                    color: Colors.white,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Únete a Nosotros',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Sé parte del cambio que nuestro planeta necesita',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Información sobre el voluntariado
                  if (!_showForm) ...[
                    _buildInfoSection(),
                    SizedBox(height: 30),
                    
                    // Botón para mostrar formulario
                    Center(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _showForm = true;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          elevation: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.how_to_reg),
                            SizedBox(width: 8),
                            Text(
                              'Solicitar ser Voluntario',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  // Formulario de registro
                  if (_showForm) ...[
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.person_add, color: Color(0xFF2E7D32)),
                                  SizedBox(width: 8),
                                  Text(
                                    'Formulario de Registro',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2E7D32),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 20),

                              // Cédula
                              TextFormField(
                                controller: _cedulaController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Cédula',
                                  prefixIcon: Icon(Icons.badge),
                                  border: OutlineInputBorder(),
                                  hintText: '00112345678',
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor ingresa tu cédula';
                                  }
                                  if (value.length != 11) {
                                    return 'La cédula debe tener 11 dígitos';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 16),

                              // Nombre
                              TextFormField(
                                controller: _nombreController,
                                textCapitalization: TextCapitalization.words,
                                decoration: InputDecoration(
                                  labelText: 'Nombre',
                                  prefixIcon: Icon(Icons.person),
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor ingresa tu nombre';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 16),

                              // Apellido
                              TextFormField(
                                controller: _apellidoController,
                                textCapitalization: TextCapitalization.words,
                                decoration: InputDecoration(
                                  labelText: 'Apellido',
                                  prefixIcon: Icon(Icons.person),
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor ingresa tu apellido';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 16),

                              // Email
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: InputDecoration(
                                  labelText: 'Correo Electrónico',
                                  prefixIcon: Icon(Icons.email),
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor ingresa tu correo';
                                  }
                                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                                    return 'Ingresa un correo válido';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 16),

                              // Contraseña
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                decoration: InputDecoration(
                                  labelText: 'Contraseña',
                                  prefixIcon: Icon(Icons.lock),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword ? Icons.visibility : Icons.visibility_off,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                  ),
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor ingresa una contraseña';
                                  }
                                  if (value.length < 6) {
                                    return 'La contraseña debe tener al menos 6 caracteres';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 16),

                              // Teléfono
                              TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                decoration: InputDecoration(
                                  labelText: 'Teléfono',
                                  prefixIcon: Icon(Icons.phone),
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor ingresa tu teléfono';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 16),

                              // Matrícula (opcional)
                              TextFormField(
                                controller: _matriculaController,
                                decoration: InputDecoration(
                                  labelText: 'Matrícula (opcional)',
                                  prefixIcon: Icon(Icons.school),
                                  border: OutlineInputBorder(),
                                  hintText: 'Se generará automáticamente si se deja vacío',
                                ),
                              ),
                              SizedBox(height: 24),

                              // Botones
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: _isLoading ? null : () {
                                        setState(() {
                                          _showForm = false;
                                        });
                                        _clearForm();
                                      },
                                      child: Text('Cancelar'),
                                    ),
                                  ),
                                  SizedBox(width: 16),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _isLoading ? null : _submitVolunteerRequest,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Color(0xFF2E7D32),
                                        foregroundColor: Colors.white,
                                      ),
                                      child: _isLoading
                                          ? SizedBox(
                                              height: 20,
                                              width: 20,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : Text('Enviar Solicitud'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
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
    );
  }

  Widget _buildInfoSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info, color: Colors.blue, size: 24),
              SizedBox(width: 8),
              Text(
                'Sobre el Voluntariado',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            'Como voluntario del Ministerio de Medio Ambiente, tendrás la oportunidad de contribuir directamente a la conservación de nuestros recursos naturales y la protección del medio ambiente dominicano.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.blue.shade700,
              height: 1.5,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Beneficios:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          SizedBox(height: 8),
          _buildBenefitItem('Certificación de voluntariado'),
          _buildBenefitItem('Capacitaciones ambientales'),
          _buildBenefitItem('Experiencia profesional'),
          _buildBenefitItem('Red de contactos'),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(String benefit) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 16),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              benefit,
              style: TextStyle(
                fontSize: 14,
                color: Colors.blue.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}