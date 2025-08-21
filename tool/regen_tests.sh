#!/bin/bash

mkdir -p ./build
dart compile aot-snapshot -o build/vcg bin/varioqub_configs_generator.dart
for config_path in $(find ./testcases -name "*.xml") 
do
    dartaotruntime build/vcg -c $config_path -o "${config_path%.*}.g.dart"
    echo "Code generation for ${config_path} completed! ✅"
done