import 'package:flutter/material.dart';
import 'package:yumjar/widgets/profile_form.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => const ProfileForm(FormMode.edit);
}
