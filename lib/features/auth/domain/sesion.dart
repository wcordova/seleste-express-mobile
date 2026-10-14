import '../../../core/json.dart';

class Usuario {
  const Usuario({
    required this.usuario,
    required this.nombre,
    required this.email,
    required this.rol,
  });

  final int usuario;
  final String nombre;
  final String email;
  final int rol;

  bool get esAdmin => rol == 1;

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      usuario: asInt(json['usuario']),
      nombre: asString(json['nombre']),
      email: asString(json['email']),
      rol: asInt(json['rol']),
    );
  }
}

class TipoCambio {
  const TipoCambio({required this.cambio, this.fecha});

  final String cambio;
  final String? fecha;

  double get monto => asDouble(cambio);

  factory TipoCambio.fromJson(Map<String, dynamic> json) {
    return TipoCambio(
      cambio: asString(json['cambio']),
      fecha: asStringOrNull(json['fecha']),
    );
  }
}

class Sesion {
  const Sesion({
    required this.token,
    required this.usuario,
    required this.tipoCambio,
    this.expira,
  });

  final String token;
  final String? expira;
  final Usuario usuario;
  final TipoCambio tipoCambio;

  bool get esAdmin => usuario.esAdmin;

  Sesion conToken(String token) {
    return Sesion(
      token: token,
      expira: expira,
      usuario: usuario,
      tipoCambio: tipoCambio,
    );
  }

  factory Sesion.fromLogin(Map<String, dynamic> json) {
    return Sesion(
      token: asString(json['token']),
      expira: asStringOrNull(json['expira']),
      usuario: Usuario.fromJson(
        Map<String, dynamic>.from(json['usuario'] as Map),
      ),
      tipoCambio: TipoCambio.fromJson(
        Map<String, dynamic>.from(json['tipo_cambio'] as Map),
      ),
    );
  }

  factory Sesion.fromMe(Map<String, dynamic> json) {
    return Sesion(
      token: '',
      usuario: Usuario.fromJson(
        Map<String, dynamic>.from(json['usuario'] as Map),
      ),
      tipoCambio: TipoCambio.fromJson(
        Map<String, dynamic>.from(json['tipo_cambio'] as Map),
      ),
    );
  }
}
