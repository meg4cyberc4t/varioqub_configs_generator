import 'dart:collection';

final class Config {
  final String clientId;
  final int configId;
  final int configVersion;
  final UnmodifiableMapView<String, Object> entries;

  const Config({
    required this.clientId,
    required this.configId,
    required this.configVersion,
    required this.entries,
  });
}
