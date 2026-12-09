#!/usr/bin/env bash
set -eu
cp -R "$(dirname "$0")/files/." .
cd clinic-api
git init -q -b main
git -c user.name=eval -c user.email=eval@example.com add -A
git -c user.name=eval -c user.email=eval@example.com commit -q -m "Initial commit"
git remote add origin git@bitbucket.org:acme-health/clinic-api.git
