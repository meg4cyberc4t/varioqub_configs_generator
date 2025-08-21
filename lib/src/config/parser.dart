import 'dart:collection';

import 'package:varioqub_configs_generator/src/config/config.dart';
import 'package:xml/xml.dart';

base class ParseException implements Exception {
  final String message;
  final String usage;

  const ParseException(this.message, this.usage);

  @override
  String toString() => '$message\n\n$usage';
}

/// Class for parsing xml configuration file and collecting information
/// in [Config]. Accepts an [XmlDocument] for reading and searches for keys
/// in the [parse] method.
class ConfigParser {
  final XmlDocument document;

  const ConfigParser(this.document);

  Config parse() {
    final defaults = document.getElement('defaults');
    if (defaults == null) {
      throw const ParseException(
        'No information about value configuration. '
            'Check the configuration file for errors',
        'To resolve this, you can try reloading the default configuration. '
            'After reloading, confirm that the file path is correct.',
      );
    }
    final clientId = defaults.getAttribute('client_id');
    if (clientId == null) {
      throw const ParseException(
        "The 'clientId' key is either not present or its value is not a"
            ' valid. Check the configuration file for errors',
        'To resolve this, you can try reloading the default configuration. '
            'After reloading, confirm that the file path is correct.',
      );
    }
    final configId = int.tryParse(defaults.getAttribute('config_id') ?? '');
    if (configId == null) {
      throw const ParseException(
        "The 'configId' key is either not present or its value is not a"
            ' valid number. Check the configuration file for errors',
        'To resolve this, you can try reloading the default configuration. '
            'After reloading, confirm that the file path is correct.',
      );
    }
    final configVersion = int.tryParse(
      defaults.getAttribute('config_version') ?? '',
    );
    if (configVersion == null) {
      throw const ParseException(
        "The 'configVersion' key is either not present or its value is not a"
            ' valid number. Check the configuration file for errors',
        'To resolve this, you can try reloading the default configuration. '
            'After reloading, confirm that the file path is correct.',
      );
    }
    final entries = Map<String, Object>.fromEntries(
      document.findAllElements('entry').map((final entry) {
        final $value = entry.findElements('value').single.innerText;
        return MapEntry(
          entry.findElements('key').single.innerText,
          int.tryParse($value) ??
              double.tryParse($value) ??
              bool.tryParse($value) ??
              $value,
        );
      }),
    );

    return Config(
      clientId: clientId,
      configId: configId,
      configVersion: configVersion,
      entries: UnmodifiableMapView(entries),
    );
  }
}
