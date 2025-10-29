// lib/saved_data_screen.dart
import 'package:flutter/material.dart';
import 'data_service.dart';

class SavedDataScreen extends StatelessWidget {
  final DataService _dataService = DataService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Datos Ingresados'),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_forever),
            onPressed: () async {
              await _dataService.clearAllData();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Todos los datos han sido eliminados')),
              );
              Navigator.of(context).pop(); // Vuelve al Home
            },
          ),
        ],
      ),
      body: FutureBuilder<List<String>>(
        future: _dataService.getSavedData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final dataList = snapshot.data ?? [];

          if (dataList.isEmpty) {
            return Center(
              child: Text(
                'No hay datos guardados aún.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: dataList.length,
            itemBuilder: (context, index) {
              return Card(
                margin: EdgeInsets.symmetric(vertical: 6),
                child: ListTile(title: Text(dataList[index])),
              );
            },
          );
        },
      ),
    );
  }
}
