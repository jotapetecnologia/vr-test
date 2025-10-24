import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vr_test_flutter/app/messages/repositories/messages_repository.dart';

import 'app/messages/messages_screen.dart';
import 'app/messages/store/messages_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const VrTestApp());
}

class VrTestApp extends StatelessWidget {
  const VrTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MessagesStore(
        messagesRepository: MessagesRepositoryImpl(
          dio: Dio(
            BaseOptions(
              baseUrl: const String.fromEnvironment(
                'BASE_URL',
                defaultValue: 'http://localhost:3003',
              ),
            ),
          ),
        ),
      ),
      child: MaterialApp(home: MessagesScreen()),
    );
  }
}
