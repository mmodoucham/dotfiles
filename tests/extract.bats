#!/usr/bin/env bats

load helpers

setup() {
    EXTRACT="$REPO_ROOT/scripts/extract.sh"
    cd "$BATS_TEST_TMPDIR" || return 1
    mkdir src
    echo "hello" >src/file.txt
}

@test "extract: prints usage and fails without arguments" {
    run "$EXTRACT"
    [ "$status" -eq 1 ]
    [[ "$output" == *"Usage: extract"* ]]
}

@test "extract: fails on missing file" {
    run "$EXTRACT" nope.tar.gz
    [ "$status" -eq 1 ]
    [[ "$output" == *"File not found"* ]]
}

@test "extract: fails on unknown format" {
    touch data.unknown
    run "$EXTRACT" data.unknown
    [ "$status" -eq 1 ]
    [[ "$output" == *"unknown format"* ]]
}

@test "extract: extracts tar.gz" {
    tar czf archive.tar.gz -C src file.txt
    run "$EXTRACT" archive.tar.gz
    [ "$status" -eq 0 ]
    [ "$(cat file.txt)" = "hello" ]
}

@test "extract: extracts tar" {
    tar cf archive.tar -C src file.txt
    run "$EXTRACT" archive.tar
    [ "$status" -eq 0 ]
    [ "$(cat file.txt)" = "hello" ]
}

@test "extract: extracts zip" {
    command -v zip >/dev/null || skip "zip not installed"
    (cd src && zip -q ../archive.zip file.txt)
    run "$EXTRACT" archive.zip
    [ "$status" -eq 0 ]
    [ "$(cat file.txt)" = "hello" ]
}
