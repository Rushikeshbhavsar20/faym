import 'package:faym/features/auth/models/user_model.dart';
import 'package:faym/features/auth/providers/signup_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class UserDetailsScreen extends ConsumerWidget {
  const UserDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ModalRoute.of(context)!.settings.arguments as UserModel;

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Details'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Profile Pic
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.deepPurple.shade100,
              backgroundImage: user.profilePhotoUrl != null
                  ? NetworkImage(user.profilePhotoUrl!)
                  : null,
              child: user.profilePhotoUrl == null
                  ? Text(
                      user.fullName.isEmpty
                          ? '?'
                          : user.fullName[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 40,
                        color: Colors.deepPurple,
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 24),

            _buildDetailTile(
              'Signup Type',
              user.signupType == SignupType.google ? 'Google' : 'Manual',
            ),
            _buildDetailTile('Full Name', user.fullName),

            if (user.email != null) _buildDetailTile('Email', user.email!),

            if (user.username != null)
              _buildDetailTile('Username', user.username!),

            if (user.dob != null)
              _buildDetailTile(
                'Date of Birth',
                DateFormat('yMMMd').format(user.dob!),
              ),

            if (user.gender != null) _buildDetailTile('Gender', user.gender!),

            if (user.instagramHandle != null)
              _buildDetailTile('Instagram', user.instagramHandle!),

            if (user.youtubeHandle != null)
              _buildDetailTile('YouTube', user.youtubeHandle!),

            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () async {
                try {
                  // Sign out from Firebase
                  await FirebaseAuth.instance.signOut();

                  //Sign out from Google
                  final googleSignIn = ref.read(googleSignInProvider);
                  if (await googleSignIn.isSignedIn()) {
                    await googleSignIn.signOut();
                  }

                  ref.invalidate(googleUserProvider);
                  ref.invalidate(manualSignupProvider);

                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/',
                      (route) => false,
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Successfully signed out. Please sign in again.',
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error signing out: $e')),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade50,
                foregroundColor: Colors.red,
              ),
              child: const Text('Sign Out'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailTile(String label, String value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 0,
      color: Colors.grey.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        title: Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}
