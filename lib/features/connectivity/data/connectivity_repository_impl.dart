import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:graphql/client.dart';

import '../domain/entities/service_status.dart';
import '../domain/repositories/connectivity_repository.dart';

/// Sonda: consulta mínima para saber si PokeAPI responde.
const _healthCheckQuery = '{ __typename }';

/// Doble chequeo de conectividad: mira la red del dispositivo y, si hay,
/// prueba que PokeAPI responda de verdad.
class ConnectivityRepositoryImpl implements ConnectivityRepository {
  ConnectivityRepositoryImpl(
    this._connectivity,
    this._client, {
    this.healthCheckTimeout = const Duration(seconds: 5),
    this.debounce = const Duration(milliseconds: 1500),
    this.recheckInterval = const Duration(seconds: 30),
  });

  final Connectivity _connectivity;
  final GraphQLClient _client;
  final Duration healthCheckTimeout;
  final Duration debounce;
  final Duration recheckInterval;

  // --- Monitor compartido: uno solo para toda la app ---

  /// Altavoz: un solo monitor que reparte cada estado a todos los oyentes
  /// (el indicador y el coordinador de sincronizacion). Arranca con el
  /// primer oyente y se apaga cuando se va el ultimo.
  late final StreamController<ServiceStatus> _broadcast =
      StreamController<ServiceStatus>.broadcast(
        onListen: _startMonitor,
        onCancel: _stopMonitor,
      );

  /// Escucha de los cambios de red del dispositivo.
  StreamSubscription<List<ConnectivityResult>>? _networkSubscription;

  /// Espera tras un cambio de red, para no comprobar en cada parpadeo.
  Timer? _debounceTimer;

  /// Comprobacion periodica cada [recheckInterval].
  Timer? _recheckTimer;

  /// Ultimo estado repartido; se le entrega al oyente que llega tarde.
  ServiceStatus? _lastEmitted;

  /// Turno de la comprobacion: si llega una mas nueva, la vieja se descarta.
  var _ticket = 0;

  /// Realiza un chequeo puntual de conectividad en dos pasos:
  /// 1. Hardware (connectivity_plus).
  /// 2. Ping real a la API (solo si hay red local).
  @override
  Future<ServiceStatus> checkNow() async {
    final results = await _connectivity.checkConnectivity();
    final isCompletelyOffline = results.every(
      (result) => result == ConnectivityResult.none,
    );

    if (isCompletelyOffline) {
      return ServiceStatus.offline;
    }

    return _pingApi();
  }

  /// Latido de PokeAPI: ejecuta la consulta GraphQL mínima.
  /// Si ocurre un error o el tiempo supera [healthCheckTimeout], asume que está caída (unavailable).
  Future<ServiceStatus> _pingApi() async {
    try {
      final result = await _client
          .query(QueryOptions(document: gql(_healthCheckQuery)))
          .timeout(healthCheckTimeout);
      if (result.hasException) {
        return ServiceStatus.unavailable;
      }
      return ServiceStatus.online;
    } on TimeoutException {
      // La API tardo mas de 5 segundos
      return ServiceStatus.unavailable;
    } catch (_) {
      // Cualquier otro error inesperado
      return ServiceStatus.unavailable;
    }
  }

  /// Escucha continua: emite "checking" y luego el resultado de cada
  /// comprobacion. Revisa al cambiar la red (tras [debounce]) y cada
  /// [recheckInterval], y solo emite cuando el estado cambia.
  ///
  /// Reparto: todos los que llaman reciben el mismo monitor. El que llega
  /// cuando ya esta en marcha recibe primero el ultimo estado conocido, sin
  /// provocar otra comprobacion.
  @override
  Stream<ServiceStatus> watchStatus() {
    return Stream.multi((listener) {
      final last = _lastEmitted;
      if (last != null) {
        listener.add(last);
      }

      final subscription = _broadcast.stream.listen(
        listener.add,
        onError: listener.addError,
        onDone: listener.close,
      );

      listener.onCancel = subscription.cancel;
    });
  }

  /// Reparte [status] por el altavoz, solo si cambio.
  void _emit(ServiceStatus status) {
    if (status == _lastEmitted) return;

    _lastEmitted = status;
    _broadcast.add(status);
  }

  /// Hace una comprobacion y reparte el resultado, si sigue siendo la mas
  /// reciente.
  Future<void> _evaluate() async {
    final localTicket = ++_ticket;
    final result = await checkNow();
    if (localTicket == _ticket) {
      _emit(result);
    }
  }

  /// Encendido: llega el primer oyente. Avisa "checking", comprueba ya y
  /// empieza a vigilar la red y el reloj.
  Future<void> _startMonitor() async {
    _emit(ServiceStatus.checking);

    unawaited(_evaluate());

    _networkSubscription = _connectivity.onConnectivityChanged.listen((_) {
      _debounceTimer?.cancel();
      _debounceTimer = Timer(debounce, _evaluate);
    });

    _recheckTimer = Timer.periodic(recheckInterval, (_) => _evaluate());
  }

  /// Apagado: se fue el ultimo oyente. Para todo y olvida el ultimo estado,
  /// asi el proximo encendido vuelve a empezar desde "checking".
  Future<void> _stopMonitor() async {
    _ticket++;
    _debounceTimer?.cancel();
    _recheckTimer?.cancel();
    await _networkSubscription?.cancel();

    _lastEmitted = null;
    _networkSubscription = null;
  }

  /// Comprobacion a pedido: revisa ya, sin esperar los 30 s. Sin oyentes no
  /// hace nada.
  @override
  void recheck() {
    final listener = _broadcast.hasListener;
    if (listener) unawaited(_evaluate());
  }
}
