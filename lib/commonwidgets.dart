import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// ─── Sokoni Logo Widget ────────────────────────────────────────────────────
class SokoniLogo extends StatelessWidget {
  final double size;
  const SokoniLogo({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [SokoniTheme.primaryYellow, SokoniTheme.accentYellow],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(size * 0.25),
            boxShadow: [
              BoxShadow(
                color: SokoniTheme.primaryYellow.withOpacity(0.4),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Text(
              'S',
              style: GoogleFonts.playfairDisplay(
                fontSize: size * 0.55,
                fontWeight: FontWeight.w800,
                color: SokoniTheme.primaryBlue,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'SOKONI',
          style: GoogleFonts.playfairDisplay(
            fontSize: size * 0.45,
            fontWeight: FontWeight.w900,
            color: SokoniTheme.textPrimary,
            letterSpacing: 4,
          ),
        ),
        Text(
          'Your Market, Everywhere',
          style: GoogleFonts.poppins(
            fontSize: size * 0.2,
            color: SokoniTheme.textSecondary,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

// ─── Custom Text Field ─────────────────────────────────────────────────────
class SokoniTextField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData prefixIcon;
  final bool isPassword;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;

  const SokoniTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    required this.controller,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.onChanged,
  });

  @override
  State<SokoniTextField> createState() => _SokoniTextFieldState();
}

class _SokoniTextFieldState extends State<SokoniTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.isPassword && _obscure,
      keyboardType: widget.keyboardType,
      style: GoogleFonts.poppins(color: SokoniTheme.textPrimary, fontSize: 15),
      validator: widget.validator,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        prefixIcon: Icon(widget.prefixIcon, size: 20),
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(
                  _obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: SokoniTheme.textMuted,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : null,
      ),
    );
  }
}

// ─── Gradient Button ───────────────────────────────────────────────────────
class SokoniButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool outlined;

  const SokoniButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(text),
      );
    }

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: SokoniTheme.primaryBlue,
              ),
            )
          : Text(text),
    );
  }
}

// ─── Snackbar Helper ───────────────────────────────────────────────────────
void showSokoniSnackbar(
  BuildContext context,
  String message, {
  bool isError = false,
  bool isSuccess = false,
}) {
  ScaffoldMessenger.of(context).clearSnackBars();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(
            isError
                ? Icons.error_outline_rounded
                : isSuccess
                ? Icons.check_circle_outline_rounded
                : Icons.info_outline_rounded,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
            ),
          ),
        ],
      ),
      backgroundColor: isError
          ? SokoniTheme.errorColor
          : isSuccess
          ? SokoniTheme.successColor
          : SokoniTheme.accentBlue,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 4),
    ),
  );
}

// ─── Decorative Background ─────────────────────────────────────────────────
class SokoniBackground extends StatelessWidget {
  final Widget child;
  const SokoniBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Deep background
        Container(color: SokoniTheme.darkBg),
        // Top glow
        Positioned(
          top: -80,
          right: -60,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  SokoniTheme.primaryYellow.withOpacity(0.12),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        // Bottom glow
        Positioned(
          bottom: -100,
          left: -80,
          child: Container(
            width: 340,
            height: 340,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  SokoniTheme.accentBlue.withOpacity(0.15),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        // Dot pattern overlay
        Positioned.fill(child: CustomPaint(painter: _DotPatternPainter())),
        child,
      ],
    );
  }
}

class _DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SokoniTheme.divider.withOpacity(0.4)
      ..strokeWidth = 1;

    const spacing = 28.0;
    const radius = 1.2;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Auth Divider ──────────────────────────────────────────────────────────
class AuthDivider extends StatelessWidget {
  final String text;
  const AuthDivider({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: SokoniTheme.divider)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            text,
            style: GoogleFonts.poppins(
              color: SokoniTheme.textMuted,
              fontSize: 12,
            ),
          ),
        ),
        const Expanded(child: Divider(color: SokoniTheme.divider)),
      ],
    );
  }
}
