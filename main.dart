import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(MyApp());
}

const String API_BASE = 'https://api.reddy.team';
const String API_TOKEN = '<PUT_YOUR_API_TOKEN_HERE>';

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reddy Demo ♥️',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _log = 'Ready.';
  String _token = API_TOKEN;

  void _appendLog(String s) {
    setState(() {
      _log = '${DateTime.now().toIso8601String()} - $s\n' + _log;
    });
  }

  Future<Map<String, String>> _authHeaders() async {
    if (_token.isEmpty) {
      final token = await _askForToken();
      setState(() => _token = token ?? '');
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_token',
    };
  }

  Future<String?> _askForToken() async {
    String? value;
    await showDialog<void>(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: Text('Enter API token'),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(hintText: 'Paste your API token'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                value = controller.text.trim();
                Navigator.of(context).pop();
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
    return value;
  }

  Future<void> _callEndpoint(String endpoint, {String method = 'GET', Map<String, dynamic>? body}) async {
    _appendLog('Calling $method $endpoint');
    try {
      final headers = await _authHeaders();
      http.Response res;
      if (method == 'GET') {
        res = await http.get(Uri.parse('$API_BASE$endpoint'), headers: headers);
      } else {
        res = await http.post(Uri.parse('$API_BASE$endpoint'), headers: headers, body: jsonEncode(body ?? {}));
      }
      _appendLog('Status: ${res.statusCode}');
      _appendLog('Body: ${res.body}');
    } catch (e) {
      _appendLog('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Reddy Demo ♥️'),
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton(onPressed: () => _callEndpoint('/user/profile'), child: Text('Profile')),
                ElevatedButton(onPressed: () => _callEndpoint('/contacts'), child: Text('Contacts')),
                ElevatedButton(onPressed: () => _callEndpoint('/messages', method: 'POST', body: {'to': 'test@example.com', 'text': 'Hello ♥️'}), child: Text('Send Msg')),
                ElevatedButton(onPressed: () => _callEndpoint('/tasks', method: 'POST', body: {'title': 'Demo task ♥️'}), child: Text('Create Task')),
                ElevatedButton(onPressed: () => _callEndpoint('/notifications'), child: Text('Notifications')),
              ],
            ),
            SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(child: Text(_log)),
            ),
          ],
        ),
      ),
    );
  }
}
