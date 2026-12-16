import 'package:flutter/material.dart';
import 'package:yumjar/widgets/profile_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => const ProfileForm(FormMode.login);
}
