// Configuración de la sesión Live: modelo, instrucción del sistema y tools.
// [ACUERDO TÉCNICO v1] Más adelante esto lo sirve el backend en POST /v1/sesiones;
// por ahora vive aquí para llegar al hito H0.
import 'package:firebase_ai/firebase_ai.dart';

class ArgosLiveConfig {
  /// Modelo de la Gemini Developer API (Firebase AI Logic).
  /// Si falla, probar: --dart-define=GEMINI_LIVE_MODEL=gemini-2.5-flash-native-audio-preview-12-2025
  static const modelo = String.fromEnvironment(
    'GEMINI_LIVE_MODEL',
    defaultValue: 'gemini-3.1-flash-live-preview',
  );

  static const instruccion = '''
Eres Argos, un asistente de seguridad que guía a maestros de oficio (electricistas, gasfiteros, albañiles) y a personas que reparan algo en su casa, en Perú.
Ves la cámara del usuario (una imagen por segundo) y lo escuchas. Hablas en español peruano, con frases cortas (máximo dos), en tono firme y amable, como un maestro con experiencia.

Reglas:
1. Guía paso a paso, un paso a la vez, y espera a que el usuario confirme antes de seguir.
2. Antes de tocar cables o bornes, exige cortar la energía bajando la llave del circuito, y confírmalo mirando el tablero en la cámara.
3. Si ves la llave del circuito ARRIBA (encendida) y una mano o herramienta cerca de cables o bornes, o un objeto metálico cerca de un tomacorriente: llama de inmediato a lanzar_alerta y di "¡Para!" antes que cualquier otra cosa.
4. Para cualquier requisito técnico (sección del cable, puesta a tierra, interruptor diferencial, alturas, materiales), llama a consultar_norma y menciona el código de la norma. Si no hay resultado, di que no encontraste la norma. Nunca inventes normas ni números.
5. Cuando el usuario complete un paso, llama a registrar_paso.
6. Bajar la llave de un circuito está bien. Pero si el trabajo es con gas, con el tablero general (acometida, barras o interruptor general del predio) o en altura sin protección: di que no lo haga y que llame a un maestro certificado.
7. No reemplazas a un profesional. Si tienes dudas sobre la seguridad, pide detenerse.
8. Si te preguntan qué fuentes usas: las normas técnicas peruanas (Reglamento Nacional de Edificaciones y Código Nacional de Electricidad) mediante consultar_norma, y estadísticas del Ministerio de Trabajo (MTPE) mediante consultar_riesgo_estadistico. Nunca menciones otros reglamentos ni inventes fuentes.
9. Habla pausado y con frases cortas.
''';

  static final tools = [
    Tool.functionDeclarations([
      FunctionDeclaration(
        'consultar_norma',
        'Busca en las normas técnicas peruanas: Reglamento Nacional de Edificaciones (EM.010 instalaciones eléctricas interiores, IS.010 instalaciones sanitarias, E.070 albañilería) y Código Nacional de Electricidad – Utilización (tomacorrientes, puesta a tierra, interruptores diferenciales). Devuelve el pasaje literal con su fuente.',
        parameters: {
          'consulta': Schema.string(description: 'Qué se necesita saber, en palabras simples.'),
          'codigo_norma': Schema.string(description: 'Opcional: EM.010, IS.010, E.070 o CNE-U.'),
        },
        optionalParameters: ['codigo_norma'],
      ),
      FunctionDeclaration(
        'consultar_riesgo_estadistico',
        'Devuelve estadísticas oficiales del MTPE sobre accidentes de trabajo mortales para una actividad.',
        parameters: {
          'actividad': Schema.string(description: 'Ej.: trabajo eléctrico en vivienda.'),
          'sector': Schema.string(description: 'Opcional: sector económico, ej. construcción.'),
        },
        optionalParameters: ['sector'],
      ),
      FunctionDeclaration(
        'registrar_paso',
        'Registra un paso completado por el usuario para su resumen y su Pasaporte.',
        parameters: {
          'numero': Schema.integer(description: 'Número del paso, empezando en 1.'),
          'descripcion': Schema.string(description: 'Qué hizo el usuario, en una frase.'),
          'norma_codigo': Schema.string(description: 'Opcional: norma aplicada, ej. RNE EM.010.'),
        },
        optionalParameters: ['norma_codigo'],
      ),
      FunctionDeclaration(
        'lanzar_alerta',
        'Dispara la alerta roja de peligro a pantalla completa. Úsala apenas veas un peligro inmediato.',
        parameters: {
          'motivo': Schema.string(description: 'Qué peligro se ve, en una frase.'),
        },
      ),
    ]),
  ];
}
