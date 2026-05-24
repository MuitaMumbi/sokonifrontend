import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'dart:async';

class ActivationScreen extends StatefulWidget {
  final String email;
  const ActivationScreen({super.key, required this.email});

  @override
  State<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends State<ActivationScreen>
    with TickerProviderStateMixin {
  final _codeController = TextEditingController();
  bool _isLoading = false;
  bool _isResending = false;
  String _currentCode = '';

  // Countdown timer
  int _secondsRemaining = 60;
  Timer? _timer;
  bool _canResend = false;

  late AnimationController _fadeCtrl;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _pulseAnim = Tween<double>(
      begin: 1.0,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _fadeCtrl.forward();
    _pulseCtrl.repeat(reverse: true);
    _startCountdown();
  }

  void _startCountdown() {
    setState(() {
      _secondsRemaining = 60;
      _canResend = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsRemaining <= 1) {
        t.cancel();
        setState(() => _canResend = true);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fadeCtrl.dispose();
    _pulseCtrl.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _handleActivate() async {
    if (_currentCode.length < 6) {
      showSokoniSnackbar(
        context,
        'Please enter the complete 6-digit code',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    final response = await ApiService.activateAccount(
      email: widget.email,
      code: _currentCode,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (response.success) {
      showSokoniSnackbar(
        context,
        '🎉 Account activated! You can now sign in.',
        isSuccess: true,
      );
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } else {
      showSokoniSnackbar(context, response.message, isError: true);
    }
  }

  Future<void> _handleResend() async {
    if (!_canResend) return;
    setState(() => _isResending = true);

    final response = await ApiService.resendActivationCode(email: widget.email);

    if (!mounted) return;
    setState(() => _isResending = false);

    if (response.success) {
      showSokoniSnackbar(
        context,
        'A new activation code has been sent!',
        isSuccess: true,
      );
      _startCountdown();
    } else {
      showSokoniSnackbar(context, response.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maskedEmail = _maskEmail(widget.email);

    return Scaffold(
      body: SokoniBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeCtrl,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // Back button
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: SokoniTheme.surfaceColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: SokoniTheme.divider),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: SokoniTheme.textPrimary,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Email icon with pulse
                    ScaleTransition(
                      scale: _pulseAnim,
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              SokoniTheme.primaryYellow.withOpacity(0.3),
                              SokoniTheme.primaryYellow.withOpacity(0.05),
                            ],
                          ),
                          border: Border.all(
                            color: SokoniTheme.primaryYellow.withOpacity(0.5),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.mark_email_read_outlined,
                          size: 40,
                          color: SokoniTheme.primaryYellow,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    Text(
                      'Check Your Email',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: SokoniTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'We sent a 6-digit activation code to',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: SokoniTheme.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: SokoniTheme.primaryYellow.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: SokoniTheme.primaryYellow.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        maskedEmail,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: SokoniTheme.primaryYellow,
                        ),
                      ),
                    ),
                    const SizedBox(height: 44),

                    // PIN Code Input
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: PinCodeTextField(
                        appContext: context,
                        length: 6,
                        controller: _codeController,
                        onChanged: (v) => setState(() => _currentCode = v),
                        onCompleted: (v) => _handleActivate(),
                        animationType: AnimationType.scale,
                        animationDuration: const Duration(milliseconds: 200),
                        keyboardType: TextInputType.number,
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          borderRadius: BorderRadius.circular(14),
                          fieldHeight: 60,
                          fieldWidth: 48,
                          activeFillColor: SokoniTheme.surfaceColor,
                          inactiveFillColor: SokoniTheme.cardBg,
                          selectedFillColor: SokoniTheme.surfaceColor,
                          activeColor: SokoniTheme.primaryYellow,
                          inactiveColor: SokoniTheme.divider,
                          selectedColor: SokoniTheme.primaryYellow,
                          borderWidth: 2,
                        ),
                        enableActiveFill: true,
                        textStyle: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: SokoniTheme.textPrimary,
                        ),
                        cursorColor: SokoniTheme.primaryYellow,
                        cursorHeight: 24,
                        backgroundColor: Colors.transparent,
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Activate Button
                    SokoniButton(
                      text: 'Activate Account',
                      onPressed: _handleActivate,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 28),

                    // Resend section
                    Column(
                      children: [
                        Text(
                          "Didn't receive the code?",
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: SokoniTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _canResend
                            ? GestureDetector(
                                onTap: _isResending ? null : _handleResend,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: SokoniTheme.primaryYellow,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: _isResending
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: SokoniTheme.primaryYellow,
                                          ),
                                        )
                                      : Text(
                                          'Resend Code',
                                          style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: SokoniTheme.primaryYellow,
                                          ),
                                        ),
                                ),
                              )
                            : Text.rich(
                                TextSpan(
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: SokoniTheme.textMuted,
                                  ),
                                  children: [
                                    const TextSpan(text: 'Resend in '),
                                    TextSpan(
                                      text: '${_secondsRemaining}s',
                                      style: const TextStyle(
                                        color: SokoniTheme.primaryYellow,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Back to login
                    Text.rich(
                      TextSpan(
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: SokoniTheme.textMuted,
                        ),
                        children: [
                          const TextSpan(text: 'Wrong email? '),
                          TextSpan(
                            text: 'Go back',
                            style: const TextStyle(
                              color: SokoniTheme.textSecondary,
                              decoration: TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final name = parts[0];
    final domain = parts[1];
    if (name.length <= 2) return email;
    final masked = '${name.substring(0, 2)}${'*' * (name.length - 2)}@$domain';
    return masked;
  }
}
