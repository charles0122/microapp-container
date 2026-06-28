import 'package:flutter/material.dart';
import 'package:microapp_flutter/microapp_flutter.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await MicroAppSDK.init(
    appId: 'demo_app_id',
    appSecret: 'demo_app_secret',
    serverUrl: 'https://demo.microapp.com',
    debug: true,
    logLevel: LogLevel.debug,
    maxConcurrentApplets: 5,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MicroApp Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
