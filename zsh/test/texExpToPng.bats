#!/usr/bin/env bats
# Runs the zsh program whole (bats cannot source a zsh file) and checks its
# exit status and messages.

setup() {
    cd "$BATS_TEST_TMPDIR" || return 1
}

@test "a command line without an expression is rejected" {
    run zsh "$BATS_TEST_DIRNAME/../src/texExpToPng" --size 800 --output out.png
    [[ "$status" -eq 1 ]]
    [[ "$output" == "one of --exp/-e or --file/-f is required" ]]
}

@test "a flag without its value is rejected with a usage message" {
    run zsh "$BATS_TEST_DIRNAME/../src/texExpToPng" --exp 'x' --size
    [[ "$status" -eq 1 ]]
    [[ "$output" == "--size needs a value" ]]
}

@test "an unknown option is rejected" {
    run zsh "$BATS_TEST_DIRNAME/../src/texExpToPng" --colour red
    [[ "$status" -eq 1 ]]
    [[ "$output" == "unknown option: --colour" ]]
}
