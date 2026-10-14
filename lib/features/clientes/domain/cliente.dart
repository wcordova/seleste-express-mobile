import '../../../core/json.dart';

class Cliente {
  const Cliente({
    required this.cliente,
    required this.nombres,
    required this.apellidos,
    required this.direccion,
    required this.pais,
    required this.ciudad,
    this.correo,
    this.telefono,
    this.cui,
    this.nit,
    this.codigoPostal,
    this.inactivo = false,
    this.paisNombre,
    this.ciudadNombre,
  });

  final int cliente;
  final String nombres;
  final String apellidos;
  final String direccion;
  final String pais;
  final int ciudad;
  final String? correo;
  final String? telefono;
  final String? cui;
  final String? nit;
  final String? codigoPostal;
  final bool inactivo;
  final String? paisNombre;
  final String? ciudadNombre;

  String get nombreCompleto => '$nombres $apellidos'.trim();

  Map<String, dynamic> toJson() {
    return {
      'nombres': nombres,
      'apellidos': apellidos,
      'direccion': direccion,
      'pais': pais,
      'ciudad': ciudad,
      'correo': correo,
      'telefono': telefono,
      'cui': cui,
      'nit': nit,
      'codigo_postal': codigoPostal,
      'inactivo': inactivo,
    };
  }

  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      cliente: asInt(json['cliente']),
      nombres: asString(json['nombres']),
      apellidos: asString(json['apellidos']),
      direccion: asString(json['direccion']),
      pais: asString(json['pais']),
      ciudad: asInt(json['ciudad']),
      correo: asStringOrNull(json['correo']),
      telefono: asStringOrNull(json['telefono']),
      cui: asStringOrNull(json['cui']),
      nit: asStringOrNull(json['nit']),
      codigoPostal: asStringOrNull(json['codigo_postal']),
      inactivo: asInt(json['inactivo']) == 1 || json['inactivo'] == true,
      paisNombre: asStringOrNull(json['pais_nombre']),
      ciudadNombre: asStringOrNull(json['ciudad_nombre']),
    );
  }
}
