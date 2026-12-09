#!/usr/bin/env bash
set -eu
cp -R "$(dirname "$0")/files/." .
cd acme-api
git init -q -b main
git -c user.name=eval -c user.email=eval@example.com add -A
git -c user.name=eval -c user.email=eval@example.com commit -q -m "Initial commit"
git remote add origin https://github.com/acme-example/acme-api.git
