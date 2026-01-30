import 'package:faym/features/auth/providers/signup_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:slider_button/slider_button.dart';

class ManualSignupScreen extends ConsumerStatefulWidget {
  const ManualSignupScreen({super.key});

  @override
  ConsumerState<ManualSignupScreen> createState() => _ManualSignupScreenState();
}

class _ManualSignupScreenState extends ConsumerState<ManualSignupScreen> {
  final _formKey = GlobalKey<FormState>();

  // Date Picker
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(
        const Duration(days: 365 * 13),
      ), // Default to 13 years ago
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      ref.read(manualSignupProvider.notifier).updateDob(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final signupState = ref.watch(manualSignupProvider);
    final isFormValid = signupState.isValid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign up'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Create your account',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // Full Name
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                onChanged: (val) =>
                    ref.read(manualSignupProvider.notifier).updateName(val),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Username
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(Icons.alternate_email),
                ),
                onChanged: (val) =>
                    ref.read(manualSignupProvider.notifier).updateUsername(val),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  if (val.length < 3) return 'At least 3 characters';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Date of Birth
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    signupState.dob == null
                        ? 'Select Date'
                        : DateFormat('yyyy-MM-dd').format(signupState.dob!),
                    style: TextStyle(
                      color: signupState.dob == null
                          ? Colors.grey
                          : Colors.black87,
                    ),
                  ),
                ),
              ),

              if (signupState.dob != null) ...[
                Builder(
                  builder: (context) {
                    final age =
                        DateTime.now().difference(signupState.dob!).inDays /
                        365;
                    if (age < 13) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 6, left: 12),
                        child: Text(
                          'Must be at least 13 years old',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12,
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],

              const SizedBox(height: 16),

              // Gender
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Gender',
                  prefixIcon: Icon(Icons.people_outline),
                ),
                initialValue: signupState.gender.isEmpty
                    ? null
                    : signupState.gender,
                items: const [
                  DropdownMenuItem(value: 'Male', child: Text('Male')),
                  DropdownMenuItem(value: 'Female', child: Text('Female')),
                  DropdownMenuItem(value: 'Other', child: Text('Other')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    ref.read(manualSignupProvider.notifier).updateGender(val);
                  }
                },
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Instagram
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Instagram Username',
                  prefixIcon: Icon(Icons.camera_alt_outlined),
                ),
                onChanged: (val) => ref
                    .read(manualSignupProvider.notifier)
                    .updateInstagram(val),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // YouTube
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'YouTube Channel',
                  prefixIcon: Icon(Icons.video_library_outlined),
                ),
                onChanged: (val) =>
                    ref.read(manualSignupProvider.notifier).updateYoutube(val),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 32),

              // Swipe Button
              Opacity(
                opacity: isFormValid ? 1.0 : 0.5,
                child: AbsorbPointer(
                  absorbing: !isFormValid,
                  child: SliderButton(
                    action: () async {
                      if (!isFormValid) return false;

                      final user = ref
                          .read(manualSignupProvider.notifier)
                          .createManualUser();

                      if (context.mounted) {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/user-details',
                          (route) => false,
                          arguments: user,
                        );
                      }
                      return null;
                    },
                    label: const Text(
                      "Swipe to Sign up",
                      style: TextStyle(
                        color: Color(0xff4a4a4a),
                        fontWeight: FontWeight.w500,
                        fontSize: 17,
                      ),
                    ),
                    icon: const Icon(Icons.arrow_forward, color: Colors.white),
                    backgroundColor: Colors.deepPurple.shade50,
                    buttonColor: Colors.deepPurple,
                    width: double.infinity,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
