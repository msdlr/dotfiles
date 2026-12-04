#!/usr/bin/env sh


if ! command -v appman >/dev/null; then
    PREVPWD=$PWD
    cd "$(mktemp -d)"

    if command -v wget >/dev/null; then
    wget -q https://raw.githubusercontent.com/ivan-hc/AM/main/AM-INSTALLER
    elif command -v curl >/dev/null; then
        curl -sLO https://raw.githubusercontent.com/ivan-hc/AM/main/AM-INSTALLER
    elif command -v git >/dev/null; then
        git clone https://github.com/ivan-hc/AM .
    else
        echo "Could not find a program to download AppMan"
    fi

    [ -f ./AM-INSTALLER ] && chmod a+x ./AM-INSTALLER && ./AM-INSTALLER && cd .. && rm -rf $OLDPWD
    cd $PREVPWD
    unset PREVPWD   
else
    command -v appman >/dev/null && ! command -v am >/dev/null && alias am=appman
fi