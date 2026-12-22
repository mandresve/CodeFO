#!/bin/sh
# Build and test. Arguments go to dotnet test: sh check.sh --filter WindowTests
set -e
cd "$(dirname "$0")"
DOTNET_NOLOGO=1 DOTNET_CLI_TELEMETRY_OPTOUT=1; export DOTNET_NOLOGO DOTNET_CLI_TELEMETRY_OPTOUT
exec dotnet test tests/Tests.csproj -v quiet "$@"
