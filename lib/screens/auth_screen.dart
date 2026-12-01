import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import provider
import '../state/app_state.dart'; // Import state
import '../theme.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up / Login')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 80, color: context.accent),
            const SizedBox(height: 24),
            const Text(
              'Authentication Required',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'You need an account to save patterns or start a project.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.muted),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  // 1. Mark the user as logged in
                  context.read<AppState>().loginPlaceholder();

                  // 2. Close the auth screen and go back to the pattern
                  Navigator.pop(context);

                  // 3. Show a success message
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Successfully logged in! You can now save and start projects.',
                      ),
                    ),
                  );
                },
                child: const Text('Continue (Simulate Login)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
