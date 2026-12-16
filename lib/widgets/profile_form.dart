import 'package:flutter/material.dart';
import 'package:yumjar/core/app_assets.dart';
import 'package:yumjar/core/app_routes.dart';
import 'package:yumjar/services/local_storage.dart';
import 'package:yumjar/widgets/custom_button.dart';
import 'package:yumjar/widgets/custom_text_field.dart';
import 'package:yumjar/widgets/decorative_background.dart';
import 'package:yumjar/widgets/error_widget.dart';

enum FormMode { login, signup, edit }

class ProfileForm extends StatefulWidget {
  const ProfileForm(this.mode, {super.key});
  final FormMode mode;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  bool busy = false;
  bool get edit => widget.mode == FormMode.edit;
  bool get login => widget.mode == FormMode.login;

  @override
  void initState() {
    super.initState();
    if (edit) {
      final user = LocalStorage.getUser();
      name.text = user['name']!;
      email.text = user['email']!;
    }
  }

  @override
  void dispose() {
    for (final c in [name, email, password, confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> submit({bool google = false}) async {
    if (busy || (!google && !form.currentState!.validate())) return;
    FocusScope.of(context).unfocus();
    setState(() => busy = true);
    final address = google ? 'guest@example.com' : email.text.trim();
    final user = LocalStorage.getUser();
    final same =
        user['email']!.toLowerCase() == address.toLowerCase() &&
        user['name']!.isNotEmpty;
    final display = login
        ? (same
              ? user['name']!
              : google
              ? 'Guest'
              : address.split('@').first)
        : name.text;
    final saved = await trySave(
      context,
      () => edit
          ? LocalStorage.updateUser(display, address)
          : LocalStorage.saveUser(display, address),
    );
    if (!mounted) return;
    if (!saved) {
      setState(() => busy = false);
      return;
    }
    if (edit) {
      Navigator.pop(context);
    } else {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecorativeBackground(
      waves: edit,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (edit)
                const Align(
                  alignment: Alignment.centerLeft,
                  child: BackButton(),
                )
              else
                const Brand(),
              const SizedBox(height: 20),
              Text(
                edit
                    ? 'Edit Profile'
                    : login
                    ? 'Welcome Back!'
                    : 'Create Account',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              if (edit)
                Image.asset(AppAssets.avatarPlaceholder, height: 132)
              else
                Text(
                  login
                      ? 'Discover tasty recipes in a shake!'
                      : 'Join YumJar and start discovering recipes!',
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 24),
              if (!login) CustomTextField(name, 'Name', Icons.person_outline),
              CustomTextField(
                email,
                'Email',
                Icons.alternate_email,
                email: true,
              ),
              if (!edit) ...[
                CustomTextField(
                  password,
                  'Password',
                  Icons.lock_outline,
                  password: true,
                ),
                if (!login)
                  CustomTextField(
                    confirm,
                    'Confirm password',
                    Icons.lock_outline,
                    password: true,
                    validator: (s) =>
                        s == password.text ? null : 'Passwords do not match',
                  ),
                const Text(
                  'Demo only • Use a made-up password.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
              ],
              CustomButton(
                edit
                    ? 'Save Changes'
                    : login
                    ? 'Login'
                    : 'Create Account',
                submit,
                loading: busy,
              ),
              if (login) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: busy ? null : () => submit(google: true),
                  icon: Image.asset(AppAssets.googleIcon, width: 24),
                  label: const Text('Continue with Google (demo)'),
                ),
              ],
              if (!edit) ...[
                const SizedBox(height: 20),
                Text(
                  login ? 'Don’t have an account?' : 'Already have an account?',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: busy
                      ? null
                      : () {
                          if (login) {
                            Navigator.pushNamed(context, AppRoutes.signup);
                          } else {
                            Navigator.pop(context);
                          }
                        },
                  child: Text(login ? 'Sign Up' : 'Login'),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
