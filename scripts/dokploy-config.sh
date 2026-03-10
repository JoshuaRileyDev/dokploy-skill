#!/bin/bash
# Dokploy Config Management

CONFIG_FILE="$HOME/.dokployrc"

# Helper functions
log_info() { echo -e "\033[0;34m[INFO]\033[0m $1"; }
log_success() { echo -e "\033[0;32m[SUCCESS]\033[0m $1"; }
log_error() { echo -e "\033[0;31m[ERROR]\033[0m $1" >&2; }
shell_quote() { printf '%q' "$1"; }

case "$1" in
    set)
        shift
        while [[ $# -gt 0 ]]; do
            case "$1" in
                --url)
                    DOKPLOY_API_URL="$2"
                    shift 2
                    ;;
                --key)
                    DOKPLOY_API_KEY="$2"
                    shift 2
                    ;;
                *)
                    log_error "Unknown option: $1"
                    exit 1
                    ;;
            esac
        done

        # Save the config as shell-escaped exports with restricted permissions.
        mkdir -p "$(dirname "$CONFIG_FILE")"
        umask 077
        {
            printf 'export DOKPLOY_API_URL=%s\n' "$(shell_quote "${DOKPLOY_API_URL}")"
            printf 'export DOKPLOY_API_KEY=%s\n' "$(shell_quote "${DOKPLOY_API_KEY}")"
        } > "$CONFIG_FILE"
        chmod 600 "$CONFIG_FILE"
        log_success "Config saved to $CONFIG_FILE"
        log_info "Review the file, then load it explicitly if desired: source $CONFIG_FILE"
        ;;
    show)
        echo "Dokploy Configuration:"
        echo "  API URL: ${DOKPLOY_API_URL:-not set}"
        if [ -n "${DOKPLOY_API_KEY:-}" ]; then
            echo "  API Key: ***set***"
        else
            echo "  API Key: not set"
        fi

        if [ -f "$CONFIG_FILE" ]; then
            echo ""
            echo "Config file: $CONFIG_FILE"
            echo "Permissions: $(stat -f '%Sp' "$CONFIG_FILE" 2>/dev/null || stat -c '%A' "$CONFIG_FILE" 2>/dev/null || echo 'unknown')"
            echo "To load after review: source $CONFIG_FILE"
        fi
        ;;
    *)
        echo "Usage: dokploy-config <command>"
        echo ""
        echo "Commands:"
        echo "  set --url <url> --key <key>  Set configuration"
        echo "  show                            Show current configuration"
        ;;
esac
