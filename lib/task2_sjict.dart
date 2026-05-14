import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DisasterScreen(),
    );
  }
}

class DisasterScreen extends StatefulWidget {
  @override
  State<DisasterScreen> createState() => _DisasterScreenState();
}

class _DisasterScreenState extends State<DisasterScreen> {
  List disasters = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDisasters();
  }

  Future<void> fetchDisasters() async {
    final url = Uri.parse(
      'https://www.gdacs.org/gdacsapi/api/events/geteventlist/SEARCH?profile=ARCHIVE&format=json',
    );

    try {
      final response = await http.get(url);

      print(response.body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          disasters = data['features'];
          isLoading = false;
        });
      } else {
        print("Failed to load data");
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Disaster Updates"),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: disasters.length,
        itemBuilder: (context, index) {
          final disaster = disasters[index];

          final properties = disaster['properties'];

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(
                properties['eventname'] ?? "No Name",
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Type: ${properties['eventtype']}",
                  ),
                  Text(
                    "Country: ${properties['country']}",
                  ),
                  Text(
                    "Alert Level: ${properties['alertlevel']}",
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}