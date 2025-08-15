import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:varioqub_configs_generator/src/generator.dart';

List<FileSystemEntity> findConfigFiles(final String directoryPath) {
  final directory = Directory(directoryPath);
  if (!directory.existsSync()) {
    throw ArgumentError.value(directoryPath, 'Directory is not exist!');
  }
  return directory
      .listSync(recursive: true)
      .where(
        (final entity) =>
            entity is File && path.extension(entity.path) == '.xml',
      )
      .toList(growable: false);
}

int main() {
  final configs = findConfigFiles('./testcases');
  stdout.writeln('Find ${configs.length} tests:');
  for (final config in configs) {
    final outputPath = path.setExtension(config.uri.path, '.g.dart');
    final outputFile = File(outputPath);
    final outputBefore = outputFile.existsSync()
        ? outputFile.readAsStringSync()
        : null;
    VarioqubConfigsGenerator().exec(
      configPath: config.uri.path,
      outputPath: path.setExtension(config.uri.path, '.g.dart'),
    );
    if (outputBefore == null) {
      stdout.writeln(
        'Previous version for configuration ${config.path} not found, '
        'step skipped ⏩',
      );
      continue;
    }
    final outputAfter = outputFile.readAsStringSync();
    if (outputBefore != outputAfter) {
      stdout.writeln('The code has been regenerated for ${config.path}! ⚠️');
    } else {
      stdout.writeln('Code generation for ${config.path} completed! ✅');
    }
  }
  return 0;
}
