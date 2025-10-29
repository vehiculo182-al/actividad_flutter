// lib/home_screen.dart
import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'login_screen.dart';
import 'data_service.dart';
import 'saved_data_screen.dart'; // Nueva pantalla que crearemos

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dataController = TextEditingController();
  final AuthService _authService = AuthService();
  final DataService _dataService = DataService();

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _saveData() async {
    if (_formKey.currentState!.validate()) {
      await _dataService.saveData(_dataController.text.trim());
      _showSnackBar('Dato guardado correctamente');
      _dataController.clear();
    }
  }

  void _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (context) => LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Inicio'),
        actions: [IconButton(icon: Icon(Icons.logout), onPressed: _logout)],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              child: FutureBuilder<String?>(
                future: _authService.getUsername(),
                builder: (context, snapshot) {
                  String user = snapshot.data ?? 'Usuario';
                  return Text(
                    'Bienvenido, $user!',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  );
                },
              ),
              decoration: BoxDecoration(color: Colors.blue),
            ),
            ListTile(
              leading: Icon(Icons.person),
              title: Text('Perfil'),
              onTap: () async {
                String? user = await _authService.getUsername();
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Usuario: $user')));
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.list),
              title: Text('Datos ingresados'),
              onTap: () {
                Navigator.pop(context); // Cierra el drawer
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SavedDataScreen()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.info),
              title: Text('Acerca de'),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Acerca de'),
                    content: Text('App de gestión de datos con Flutter.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('OK'),
                      ),
                    ],
                  ),
                );
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: Icon(Icons.delete, color: Colors.red),
              title: Text(
                'Eliminar mi cuenta',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () async {
                await _authService.clearRegistration();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Ingresa un dato para guardarlo:',
                style: TextStyle(fontSize: 18),
              ),
              SizedBox(height: 20),
              TextFormField(
                controller: _dataController,
                decoration: InputDecoration(
                  labelText: 'Tu dato aquí',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor ingresa algún dato';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _saveData,
                icon: Icon(Icons.save),
                label: Text('Guardar Dato'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
