import 'package:flutter/material.dart';
import 'package:yumjar/widgets/profile_form.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) => const ProfileForm(FormMode.signup);
}
