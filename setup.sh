#!/bin/bash

#-----ERROR__HANDLING-----

set -euo pipefail

#-----LOGGING__FUNCTIONS-----

info(){
    echo "[INFO] $1"
}

success(){
    echo "[OK] $1"
}

warn(){
    echo "[WARN] $1"
}

error(){
    echo "[ERROR] $1"
}

#-----FIND__PROJECT__DIRECTORY-----

SCRIPT_PATH="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_PATH"

#-----VERIFY__THE__GITEA__PROJECT-----

if [ ! -f "Makefile" ] || [ ! -f "go.mod" ]; then
    error "Not a gitea project directory"
    exit 1
fi

success "Gitea project is identified"

#-----CHECK__DEPENDENCIES__EXIST-----

check_command(){
    if ! command -v "$1" >/dev/null 2>&1; then
        error "$1 is not installed"
        exit 1
    fi
    success "$1 is installed"
}

#-----SHOW__DEPENDENCIES__VERSION-----

show_version(){

    info "Checking the $1 version"
    case "$1" in
        go)
            go version
            ;;
        *)
            "$1" --version
            ;;
    esac
}

#-----BUILD__GITEA-----

build_gitea(){

    info "Building the gitea from source"
    TAGS="bindata sqlite sqlite_unlock_notify" make build
    success "Gitea build completed"

}

#-----VERIFY__THE__BINARY-----

verify_binary(){

    if [ ! -f "./gitea" ]; then
        error "gitea binary is not found"
        exit 1
    fi

    if [ ! -x "./gitea" ]; then
        warn "Binary found but not executable, fixing permissions"
        chmod +x "./gitea"
    fi

    success "Gitea binary verified"
}

#-----CHECK__PORT-----

check_port(){

    info "Checking port 3000"

    if ss -ltn | grep -q ':3000 '; then
        error "Port 3000 is already in use"
        exit 1
    fi

    success "Port 3000 is available"
}

#-----START__GITEA__SERVER-----

start_gitea(){

    info "Starting the Gitea server"

    ./gitea web &
    GITEA_PID="$!"

    info "Waiting for Gitea to become ready"

    for i in {1..10}
    do
        if ss -ltn | grep -q ':3000'; then
            success "Gitea is ready"
            break
        fi
        sleep 1
    done

    if ! ss -ltn | grep -q ':3000'; then
        error "Gitea failed to start"
        exit 1
    fi

    success "Gitea started with PID: $GITEA_PID"

    echo ""
    echo "Gitea URL: http://localhost:3000"

    wait "$GITEA_PID"
}

#-----MAIN__EXECUTION-----

check_command git
check_command go
check_command node
check_command pnpm
check_command make

show_version git
show_version go
show_version node
show_version pnpm
show_version make

build_gitea
verify_binary
check_port
start_gitea