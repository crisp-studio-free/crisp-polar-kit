#!/bin/sh
# Add the Crisp Polar Kit MCP server to Claude Code (user scope).
# Usage:  sh claude-code-mcp-add.sh /absolute/path/to/crisp-polar-kit/mcp/server.mjs
set -eu
SERVER="${1:-$(cd "$(dirname "$0")/.." && pwd)/mcp/server.mjs}"
claude mcp add --scope user crisp-polar-kit -- node "$SERVER"
echo "Added crisp-polar-kit MCP server (node $SERVER)"
echo "Unlock the Pro tools:  node \"$SERVER\" --activate CPKM-XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX"
