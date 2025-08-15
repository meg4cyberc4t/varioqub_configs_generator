#!/bin/bash

mkdir build
dart compile exe -o build/vcg bin/main.dart
for config_path in $(find ./testcases -name "*.xml") 
do
    build/vcg -c $config_path -o "${config_path%.*}.g.dart"
    echo "Code generation for ${config_path} completed! ✅"
done