import 'package:flutter/foundation.dart';
import '../api/api_client.dart';
import '../api/models/diagnostico_model.dart';
import '../api/models/sesion_model.dart';
import 'app_config.dart';

/// Estado compartido de la aplicación:
/// - Perfil seleccionado (`maestro` | `hogar`)
/// - Modo Mock (`USE_MOCK`) sincronizado con `ApiClient`
/// - Último diagnóstico realizado (para la tarjeta de Diagnóstico reciente en Home)
/// - Último cierre de sesión (para Resumen y Pasaporte del Maestro)
class AppStateProvider extends ChangeNotifier {
  final ApiClient apiClient;

  String _perfil = 'maestro'; // 'maestro' | 'hogar'
  DiagnosticoResponse _ultimoDiagnostico =
      DiagnosticoResponse.fromJson(MockFixtures.diagnosticoAmarillo);
  CerrarSesionResponse? _ultimoResumenSesion;

  AppStateProvider({ApiClient? client})
      : apiClient = client ?? ApiClient(useMock: AppConfig.defaultUseMock);

  String get perfil => _perfil;
  bool get esMaestro => _perfil == 'maestro';
  bool get useMock => apiClient.useMock;
  DiagnosticoResponse get ultimoDiagnostico => _ultimoDiagnostico;
  CerrarSesionResponse? get ultimoResumenSesion => _ultimoResumenSesion;

  void setPerfil(String nuevoPerfil) {
    if (_perfil == nuevoPerfil) return;
    _perfil = nuevoPerfil;
    notifyListeners();
  }

  void setUseMock(bool value) {
    if (apiClient.useMock == value) return;
    apiClient.useMock = value;
    notifyListeners();
  }

  void guardarDiagnostico(DiagnosticoResponse diag) {
    _ultimoDiagnostico = diag;
    notifyListeners();
  }

  void guardarResumenSesion(CerrarSesionResponse resumen) {
    _ultimoResumenSesion = resumen;
    notifyListeners();
  }
}
