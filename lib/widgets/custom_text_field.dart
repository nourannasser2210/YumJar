import 'package:flutter/material.dart';

class CustomTextField extends StatefulWidget {
  const CustomTextField(
    this.controller,
    this.label,
    this.icon, {
    super.key,
    this.password = false,
    this.email = false,
    this.validator,
    this.hint,
  });
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool password, email;
  final String? hint;
  final FormFieldValidator<String>? validator;

  @override
  State<CustomTextField> createState() => _FieldState();
}

class _FieldState extends State<CustomTextField> {
  bool hidden = true;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: widget.controller,
      autocorrect: !widget.password && !widget.email,
      enableSuggestions: !widget.password,
      keyboardType: widget.email
          ? TextInputType.emailAddress
          : TextInputType.text,
      obscureText: widget.password && hidden,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        prefixIcon: Icon(widget.icon),
        suffixIcon: widget.password
            ? IconButton(
                tooltip: hidden ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => hidden = !hidden),
                icon: Icon(
                  hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              )
            : null,
      ),
      validator: (value) {
        final s = value?.trim() ?? '';
        if (s.isEmpty) return 'Enter your ${widget.label.toLowerCase()}';
        if (widget.email &&
            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) {
          return 'Enter a valid email';
        }
        if (widget.password && s.length < 6) return 'Use at least 6 characters';
        return widget.validator?.call(value);
      },
    ),
  );
}
