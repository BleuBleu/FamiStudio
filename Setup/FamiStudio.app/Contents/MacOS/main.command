#!/bin/sh

# Get the bundle's MacOS directory full path
DIR=$(cd "$(dirname "$0")"; pwd)

# Change these values to match your app
DLL_PATH="$DIR/FamiStudio.dll"
PROCESS_NAME=FamiStudio
APPNAME="FamiStudio"

# .NET version check
VERSION_TITLE="Cannot launch $APPNAME"
VERSION_MSG="$APPNAME requires the .NET 8.0 runtime."
DOWNLOAD_URL="https://famistudio.org/doc/install/#macos"

# Try to locate a dotnet executable that has the .NET 8.0 runtime.
# Order: dotnet on PATH -> official installer path -> Homebrew -> user-local script install
DOTNET_BIN=""
for candidate in \
    "$(command -v dotnet 2>/dev/null)" \
    "/usr/local/share/dotnet/dotnet" \
    "/opt/homebrew/opt/dotnet@8/libexec/dotnet" \
    "/usr/local/opt/dotnet@8/libexec/dotnet" \
    "$HOME/.dotnet/dotnet"
do
    if [ -n "$candidate" ] && [ -x "$candidate" ]; then
        if "$candidate" --list-runtimes 2>/dev/null | grep -q 'Microsoft.NETCore.App 8\.0'; then
            DOTNET_BIN="$candidate"
            break
        fi
    fi
done

if [ -z "$DOTNET_BIN" ]; then
    osascript \
    -e "set question to display dialog \"$VERSION_MSG\" with title \"$VERSION_TITLE\" buttons {\"Cancel\", \"Download...\"} default button 2" \
    -e "if button returned of question is equal to \"Download...\" then open location \"$DOWNLOAD_URL\""
    echo "$VERSION_TITLE"
    echo "$VERSION_MSG"
    exit 1
fi

# Create log file directory if it doesn't exist
LOG_FILE="$HOME/Library/Application Support/$APPNAME/$APPNAME.log"
mkdir -p "$(dirname "$LOG_FILE")"

# Run app using dotnet
exec -a "$PROCESS_NAME" "$DOTNET_BIN" $DOTNET_OPTIONS "$DLL_PATH" "$@" > "$LOG_FILE" 2>&1
