import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/services/service_locator.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/mail/presentation/bloc/mail_bloc.dart';
import 'features/mail/presentation/pages/reader_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  // Note: User must generate firebase_options.dart using 'flutterfire configure'
  // or provide platform specific options manually.
  // For the sake of this code challenge, we assume default app initialization works
  // if the project is configured correctly with google-services.json / GoogleService-Info.plist
  // OR we try to initialize with a dummy option if needed, but standard practice is:
  try {
     await Firebase.initializeApp();
  } catch (e) {
     print("Firebase initialization failed: $e. Make sure to configure Firebase.");
  }

  setupLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => sl<AuthBloc>()..add(AuthCheckRequested()),
        ),
        BlocProvider(
          create: (context) => sl<MailBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'Fast Gmail Reader',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          // iOS style tweaks can be done here or using CupertinoApp
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          return const ReaderPage();
        } else if (state is AuthUnauthenticated) {
          return const LoginPage();
        } else if (state is AuthFailure) {
           return Scaffold(body: Center(child: Text('Error: ${state.message}')));
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
