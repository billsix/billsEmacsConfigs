#!/usr/bin/env nu
# Runs every `@example ... --result` of a module's exported commands, each in a
# fresh `nu`, and exits 1 on a mismatch, printing the failing examples.

def main [module: path]: nothing -> nothing {
    # each command's examples, tagged with the command's name
    let examples: list<record> = (
        nu --no-config-file --commands $"use ($module) *; scope commands | where type == custom | select name examples | to nuon"
        | from nuon
        | each {|command| $command.examples | where result != null | insert command $command.name }
        | flatten
    )
    let failures: list<record> = (
        $examples
        | each {|example|
            let actual: any = (
                nu --no-config-file --commands $"use ($module) *; ($example.example) | to nuon"
                | from nuon
            )
            if $actual == $example.result { null } else { $example | insert actual $actual }
        }
        | compact
    )
    if ($failures | is-not-empty) {
        print -e ($failures | table)
        exit 1
    }
    print $"($examples | length) examples passed"
}
