#!/bin/env bash
# Corrects what RuboCop can correct safely (rubocop -a; it fails on any offense
# left), type-checks against the RBS signatures (steep check), checks the
# program's syntax with warnings (ruby -wc), and runs the minitest files. The
# tools run at the versions Gemfile.lock pins. Every step runs; the script fails
# if any step failed.
cd /root/texExpToPng || exit 1
status=0
bundle exec rubocop -a || status=1
bundle exec steep check || status=1
ruby -wc src/tex_exp_to_png.rb || status=1
for test_file in test/test_*.rb; do
    bundle exec ruby -Isrc:test "$test_file" || status=1
done
exit "$status"
