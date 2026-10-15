import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/env.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/marca.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  static const _prefUsuario = 'login_usuario';

  final _form = GlobalKey<FormState>();
  final _usuario = TextEditingController();
  final _clave = TextEditingController();
  final _focoClave = FocusNode();
  late final _entrada = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();
  late final _sacudida = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  final _version = PackageInfo.fromPlatform();
  var _ocultar = true;
  var _enviando = false;
  var _recordar = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarUsuario();
  }

  @override
  void dispose() {
    _usuario.dispose();
    _clave.dispose();
    _focoClave.dispose();
    _entrada.dispose();
    _sacudida.dispose();
    super.dispose();
  }

  Future<void> _cargarUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    final guardado = prefs.getString(_prefUsuario);
    if (!mounted || guardado == null || guardado.isEmpty) {
      return;
    }
    setState(() {
      _usuario.text = guardado;
      _recordar = true;
    });
  }

  Future<void> _guardarUsuario(String usuario) async {
    final prefs = await SharedPreferences.getInstance();
    if (_recordar) {
      await prefs.setString(_prefUsuario, usuario);
    } else {
      await prefs.remove(_prefUsuario);
    }
  }

  void _fallar([String? mensaje]) {
    HapticFeedback.mediumImpact();
    _sacudida.forward(from: 0);
    if (mensaje != null) {
      setState(() => _error = mensaje);
    }
  }

  Future<void> _entrar() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_form.currentState!.validate()) {
      _fallar();
      return;
    }
    setState(() => _enviando = true);
    final usuario = _usuario.text.trim();
    try {
      await ref
          .read(sesionProvider.notifier)
          .login(username: usuario, password: _clave.text);
      await _guardarUsuario(usuario);
    } on ApiException catch (error) {
      _fallar(error.detalle);
    } catch (_) {
      _fallar('No se pudo iniciar sesión.');
    } finally {
      if (mounted) {
        setState(() => _enviando = false);
      }
    }
  }

  Animation<double> _tramo(double inicio, double fin) => CurvedAnimation(
    parent: _entrada,
    curve: Interval(inicio, fin, curve: Curves.easeOutCubic),
  );

  Widget _aparecer(Animation<double> anim, Widget child) => FadeTransition(
    opacity: anim,
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, 0.08),
        end: Offset.zero,
      ).animate(anim),
      child: child,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final alto = MediaQuery.sizeOf(context).height;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F7FB),
        body: Stack(
          children: [
            _FondoMarca(alto: alto * 0.46),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  children: [
                    if (AppEnv.isDev)
                      const Align(
                        alignment: Alignment.centerRight,
                        child: _EtiquetaDev(),
                      )
                    else
                      const SizedBox(height: 26),
                    SizedBox(height: alto * 0.04),
                    _Encabezado(titulo: _tramo(0.1, 0.6)),
                    SizedBox(height: alto * 0.05),
                    _aparecer(
                      _tramo(0.3, 1),
                      AnimatedBuilder(
                        animation: _sacudida,
                        builder: (context, child) {
                          final t = _sacudida.value;
                          final dx = math.sin(t * math.pi * 4) * 10 * (1 - t);
                          return Transform.translate(
                            offset: Offset(dx, 0),
                            child: child,
                          );
                        },
                        child: _tarjeta(context),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FadeTransition(
                      opacity: _tramo(0.6, 1),
                      child: _PiePagina(version: _version),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjeta(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final relleno = Marca.azul.withValues(alpha: 0.05);
    final radio = BorderRadius.circular(14);
    final campo = InputDecorationTheme(
      filled: true,
      fillColor: relleno,
      prefixIconColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.focused)
            ? Marca.azul
            : scheme.onSurfaceVariant,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: radio,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radio,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radio,
        borderSide: const BorderSide(color: Marca.azul, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radio,
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radio,
        borderSide: BorderSide(color: scheme.error, width: 1.6),
      ),
      floatingLabelStyle: WidgetStateTextStyle.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.error) ? scheme.error : Marca.azul,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Marca.azulProfundo.withValues(alpha: 0.12),
            blurRadius: 32,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          inputDecorationTheme: campo,
          textSelectionTheme: const TextSelectionThemeData(
            cursorColor: Marca.azul,
          ),
        ),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _saludo(),
                style: texto.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ingresa a tu cuenta para continuar',
                style: texto.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _usuario,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const [AutofillHints.username],
                decoration: const InputDecoration(
                  labelText: 'Usuario',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (valor) =>
                    (valor ?? '').trim().isEmpty ? 'Ingresa tu usuario' : null,
                onFieldSubmitted: (_) => _focoClave.requestFocus(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _clave,
                focusNode: _focoClave,
                obscureText: _ocultar,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _ocultar = !_ocultar),
                    icon: Icon(
                      _ocultar
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (valor) =>
                    (valor ?? '').isEmpty ? 'Ingresa tu contraseña' : null,
                onFieldSubmitted: (_) => _enviando ? null : _entrar(),
              ),
              const SizedBox(height: 6),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => _recordar = !_recordar),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      value: _recordar,
                      activeColor: Marca.azul,
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      onChanged: (valor) =>
                          setState(() => _recordar = valor ?? false),
                    ),
                    Text('Recordar usuario', style: texto.bodyMedium),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                child: _error == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: MensajeError(texto: _error!, sacudir: false),
                      ),
              ),
              const SizedBox(height: 18),
              _BotonDegradado(
                cargando: _enviando,
                onPressed: _enviando ? null : _entrar,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _saludo() {
    final hora = DateTime.now().hour;
    if (hora < 12) return 'Buenos días';
    if (hora < 19) return 'Buenas tardes';
    return 'Buenas noches';
  }
}

class _FondoMarca extends StatelessWidget {
  const _FondoMarca({required this.alto});

  final double alto;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: alto,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: Marca.degradadoFondo),
          child: Stack(
            children: [
              _circulo(top: -80, right: -60, size: 220, alpha: 0.08),
              _circulo(top: alto * 0.45, left: -90, size: 200, alpha: 0.06),
              _circulo(bottom: -50, right: 40, size: 120, alpha: 0.05),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circulo({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required double size,
    required double alpha,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.titulo});

  final Animation<double> titulo;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Column(
      children: [
        const Hero(
          tag: Marca.heroLogo,
          child: LogoSeleste(size: 76, conBorde: true),
        ),
        const SizedBox(height: 18),
        FadeTransition(
          opacity: titulo,
          child: Column(
            children: [
              Text(
                'Seleste Express',
                style: texto.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Envíos rápidos y seguros',
                style: texto.bodyLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BotonDegradado extends StatelessWidget {
  const _BotonDegradado({required this.cargando, required this.onPressed});

  final bool cargando;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final radio = BorderRadius.circular(16);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: Marca.degradado,
        borderRadius: radio,
        boxShadow: [
          BoxShadow(
            color: Marca.azul.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radio,
        child: InkWell(
          borderRadius: radio,
          onTap: onPressed,
          child: SizedBox(
            height: 54,
            width: double.infinity,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: cargando
                    ? const SizedBox(
                        key: ValueKey('cargando'),
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        key: ValueKey('texto'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Entrar',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EtiquetaDev extends StatelessWidget {
  const _EtiquetaDev();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: AppEnv.baseUrl,
      triggerMode: TooltipTriggerMode.tap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.code_rounded, size: 14, color: Colors.white),
            SizedBox(width: 4),
            Text(
              'DEV',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PiePagina extends StatelessWidget {
  const _PiePagina({required this.version});

  final Future<PackageInfo> version;

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return FutureBuilder(
      future: version,
      builder: (context, snapshot) {
        final info = snapshot.data;
        return Text(
          info == null
              ? 'Seleste Express'
              : 'Seleste Express · v${info.version}',
          style: estilo,
        );
      },
    );
  }
}
