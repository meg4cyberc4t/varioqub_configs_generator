import 'dart:collection';

import 'package:varioqub_configs_generator/src/config/parser.dart'
    show ConfigParser;

/// Immutable data class for storing configuration information.
/// Used [ConfigParser] to store information after parsing the configuration
/// file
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
