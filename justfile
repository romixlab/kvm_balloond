# kvm_balloond: lends memory between KVM guests.

# `just jobs=N <recipe>` caps build and test parallelism for that run; unset leaves CARGO_BUILD_JOBS and
# NEXTEST_TEST_THREADS as inherited.
jobs := ""
export CARGO_BUILD_JOBS := if jobs != "" { jobs } else { env_var_or_default('CARGO_BUILD_JOBS', num_cpus()) }
export NEXTEST_TEST_THREADS := if jobs != "" { jobs } else { env_var_or_default('NEXTEST_TEST_THREADS', 'num-cpus') }

# Bare `just` only lists the recipes
default:
    @just --list

# `--changed` runs only the crates changed against main and those depending on them, through changedtests
# The tests: all of them (test-all), or with --changed only what changed
test *flags:
    {{ if flags == "--changed" { "changedtests run" } else { just_executable() + " test-all " + flags } }}

# Every test, no libvirt or guest needed
test-all:
    cargo nextest run --all-targets

# Format check and clippy without warnings
lint:
    cargo fmt --all --check
    cargo clippy --all-targets -- -D warnings

# Build kvm_balloond and put it on PATH; the systemd unit and config are in dist/ (README)
install:
    cargo install --locked --path .

# Bring this checkout up to main: refuses on local changes, then pull and install
deploy:
    test -z "$(git status --porcelain)" || { echo "local changes, refusing to deploy"; git status --short; exit 1; }
    git pull --ff-only
    just install
