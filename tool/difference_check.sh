#!/bin/bash

if [ $(git status --porcelain|/usr/bin/wc -l) == 0  ]; then
    echo "No changes in generated files detected"
else
    git status --porcelain
    git diff
    echo >&2 "Some changes in generated files detected!"
    exit 1
fi