import 'dart:io' show File, stdout;

import 'package:args/args.dart';
import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';
import 'package:varioqub_configs_generator/src/builder/code_builder.dart';
import 'package:varioqub_configs_generator/src/config/config.dart';
import 'package:varioqub_configs_generator/src/config/parser.dart';
import 'package:xml/xml.dart';

/// The main file for executing the generator.
/// Parses user arguments, outputs information about the package,
/// configures the code using [ConfigParser] and [CodeBuilder].
class VarioqubConfigsGenerator {
  late final ArgParser _parser;

  /// The current version of varioqub_configs_generator.
  ///
  /// This must match the version in pubspec.yaml.
  static const String version = '0.1.0';

  static const String description =
      'Command-line tool to generate Varioqub '
      'configurations from a default values file.';

  VarioqubConfigsGenerator() {
    _parser = ArgParser()
      ..addOption(
        'config',
        mandatory: true,
        abbr: 'c',
        help: 'Specify the path to the configuration file.',
        valueHelp: 'assets/appmetrica.1234567_defaults.xml',
      )
      ..addOption(
        'output',
        mandatory: true,
        abbr: 'o',
        help: 'Specify the path to the output file.',
        valueHelp: 'lib/generated/config.dart',
      )
      ..addFlag(
        'help',
        abbr: 'h',
        help: 'Print this usage information.',
        negatable: false,
      );
  }

  int parse(final List<String> arguments) {
    late final ArgResults args;
    try {
      args = _parser.parse(arguments);
    } on FormatException catch (exception) {
      stdout
        ..write(exception.message)
        ..write(_parser.usage);
      return 64;
    }
    if (args.flag('help') || args.arguments.isEmpty) {
      stdout
        ..write('Varioqub Configs Generator v$version\n\n')
        ..write('$description\n\n')
        ..write(_parser.usage);
      return 0;
    }
    final (configPath, outputPath) = (
      args.option('config')!,
      args.option('output')!,
    );
    exec(configPath: configPath, outputPath: outputPath);
    return 0;
  }

  Config _readConfig(final String path) {
    final document = XmlDocument.parse(File(path).readAsStringSync());
    return ConfigParser(document).parse();
  }

  void exec({
    required final String configPath,
    required final String outputPath,
  }) {
    final config = _readConfig(configPath);
    final generatedSpec = CodeBuilder(config).build();
    final generatedFile =
        DartFormatter(
          languageVersion: DartFormatter.latestLanguageVersion,
          trailingCommas: TrailingCommas.preserve,
        ).format(
          generatedSpec
              .accept(
                DartEmitter(
                  allocator: Allocator.simplePrefixing(),
                  orderDirectives: true,
                  useNullSafetySyntax: true,
                ),
              )
              .toString(),
        );
    File(outputPath).writeAsStringSync(generatedFile);
  }
}
