import '../entities/service_status.dart';

/// Contrato de conectividad: consultar la disponibilidad del servicio remoto.
/// La implementación vive en la capa data
abstract interface class ConnectivityRepository {
  /// Emite el estado actual y un valor nuevo cada vez que cambia.
  /// Todos los que escuchan comparten el mismo monitor: un solo chequeo de
  /// red para toda la app.
  Stream<ServiceStatus> watchStatus();

  /// Comprueba el valor del estado al momento y entrega el resultado
  Future<ServiceStatus> checkNow();

  /// Comprobacion a pedido: le pide al monitor compartido que revise ya, sin
  /// esperar al proximo chequeo. El resultado llega por [watchStatus].
  void recheck();
}
