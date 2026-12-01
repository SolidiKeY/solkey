#!/usr/bin/env bash
# Check that every upstream solc test is accounted for exactly once.
#
# Usage: scripts/solc-coverage.sh [-v] [UPSTREAM_DIR]
#
# UPSTREAM_DIR is a checkout of ethereum/solidity's test/libsolidity at the commit named in
# docs/solc-coverage.md (default: $SOLC_UPSTREAM, else a sparse clone in ${TMPDIR:-/tmp},
# fetched on first use). Every `.sol` file under semanticTests/ and smtCheckerTests/ must be
#
#   ported   named by a `/// solc:` line in semantics/*.sol,
#   open     named only by one in semantics/open/*.sol or negative/no-clean-tail/*.sol, or
#   listed   in docs/solc-coverage.md, by a file row or by the most specific directory row.
#
# A test split between a closing and an open port counts as ported. The run fails when a test
# is unaccounted for, a file row repeats or names a ported/open test, a row or a `/// solc:`
# path names nothing upstream (a deleted test is written `PATH (deleted upstream in SHA)`), a
# directory row covers nothing, a duplicate names a test that is not ported or open, or a
# reason is not one of the categories in the doc. -v prints the place of every test.

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/examples-dirs.sh"
DOC="$SCRIPT_DIR/../docs/solc-coverage.md"

verbose=0
if [ "${1:-}" = "-v" ]; then verbose=1; shift; fi

commit=$(sed -n 's/^Upstream commit: `\([0-9a-f]*\)`.*/\1/p' "$DOC" | head -1)
upstream="${1:-${SOLC_UPSTREAM:-${TMPDIR:-/tmp}/solidity-$commit/test/libsolidity}}"
if [ ! -d "$upstream/semanticTests" ]; then
    root="${upstream%/test/libsolidity}"
    echo "fetching ethereum/solidity $commit into $root" >&2
    mkdir -p "$root" && cd "$root" && git init -q \
        && git remote add origin https://github.com/ethereum/solidity.git \
        && git sparse-checkout set test/libsolidity/semanticTests test/libsolidity/smtCheckerTests \
        && git fetch -q --depth 1 --filter=blob:none origin "$commit" \
        && git checkout -q FETCH_HEAD || { echo "cannot fetch upstream" >&2; exit 2; }
    cd - >/dev/null
fi

python3 -I - "$upstream" "$DOC" "$verbose" "$SEMANTICS_DIR" "$EXAMPLES/negative/no-clean-tail" <<'PY'
import os, re, sys, glob

upstream, doc, verbose, semantics, tail = sys.argv[1], sys.argv[2], sys.argv[3] == "1", sys.argv[4], sys.argv[5]
REASONS = re.compile(r"^(unsupported: .+|compiler-only|test-harness|no-claim|duplicate of \S+|solc-warning)$")
errors = []

tests = set()
for top in ("semanticTests", "smtCheckerTests"):
    for d, _, fs in os.walk(os.path.join(upstream, top)):
        for f in fs:
            if f.endswith(".sol"):
                tests.add(os.path.relpath(os.path.join(d, f), upstream))

REF = re.compile(r"///\s*solc:\s*(.*)")
TOKEN = re.compile(r"`?((?:semanticTests/|smtCheckerTests/)?[\w./-]*(?:\{[\w,./-]+\}[\w./-]*)*\.sol)`?(\s*\(deleted upstream[^)]*\))?")
def expand(p):
    m = re.search(r"\{([^}]*)\}", p)
    if not m:
        return [p]
    return [q for alt in m.group(1).split(",") for q in expand(p[:m.start()] + alt + p[m.end():])]
def refs(files):
    found = {}
    for path in files:
        for n, line in enumerate(open(path, encoding="utf-8"), 1):
            m = REF.search(line)
            if not m:
                continue
            where = f"{os.path.relpath(path, semantics + '/..')}:{n}"
            rest, last = m.group(1), 0
            for tm in TOKEN.finditer(rest):
                if not re.fullmatch(r"[\s,;`]*(and\s+)?`?", rest[last:tm.start()]):
                    break
                last = tm.end()
                for p in expand(tm.group(1)):
                    if not p.startswith(("semanticTests/", "smtCheckerTests/")):
                        p = "semanticTests/" + p
                    if tm.group(2):
                        if p in tests:
                            errors.append(f"{where}: {p} is marked deleted but exists upstream")
                        continue
                    if p not in tests:
                        errors.append(f"{where}: {p} does not exist upstream")
                    found.setdefault(p, where)
    return found

ported = refs(sorted(glob.glob(os.path.join(semantics, "*.sol"))))
opened = refs(sorted(glob.glob(os.path.join(semantics, "open", "*.sol")) + glob.glob(os.path.join(tail, "*.sol"))))

ROW = re.compile(r"^\|\s*`([^`]+)`\s*\|\s*(.*?)\s*\|\s*$")
file_rows, dir_rows = {}, {}
in_rows = False
for n, line in enumerate(open(doc, encoding="utf-8"), 1):
    if line.startswith("## "):
        in_rows = line.startswith("## Not ported")
    m = ROW.match(line) if in_rows else None
    if not m:
        continue
    path, reason = m.group(1), m.group(2).strip()
    if re.fullmatch(r"`[^`]*`", reason):
        reason = reason[1:-1]
    where = f"docs/solc-coverage.md:{n}"
    if not REASONS.match(reason):
        errors.append(f"{where}: {path}: reason `{reason}` is not a category")
    if reason.startswith("duplicate of "):
        target = reason[len("duplicate of "):].strip("`")
        if target not in ported and target not in opened:
            errors.append(f"{where}: duplicate target {target} is not ported or open")
    rows = dir_rows if path.endswith("/") else file_rows
    if path in rows:
        errors.append(f"{where}: {path} listed twice (first at line {rows[path][1]})")
        continue
    rows[path] = (reason, n)
    if path.endswith("/"):
        if not any(t.startswith(path) for t in tests):
            errors.append(f"{where}: directory {path} has no upstream test")
    else:
        if path not in tests:
            errors.append(f"{where}: {path} does not exist upstream")
        elif path in ported or path in opened:
            errors.append(f"{where}: {path} listed twice: also ported at {ported.get(path) or opened.get(path)}")

used_dirs = set()
place = {}
for t in sorted(tests):
    if t in ported:
        place[t] = "ported"
    elif t in opened:
        place[t] = "open"
    elif t in file_rows:
        place[t] = file_rows[t][0]
    else:
        best = max((d for d in dir_rows if t.startswith(d)), key=len, default=None)
        if best is None:
            errors.append(f"unaccounted: {t}")
            continue
        used_dirs.add(best)
        place[t] = dir_rows[best][0]
for d, (_, n) in dir_rows.items():
    if d not in used_dirs and any(t.startswith(d) for t in tests):
        errors.append(f"docs/solc-coverage.md:{n}: directory row {d} covers nothing (every test has a more specific place)")

if verbose:
    for t in sorted(place):
        print(f"{t}\t{place[t]}")
counts = {}
for v in place.values():
    k = "unsupported" if v.startswith("unsupported:") else "duplicate" if v.startswith("duplicate of") else v
    counts[k] = counts.get(k, 0) + 1
print(f"{len(tests)} upstream tests: " + ", ".join(f"{k} {v}" for k, v in sorted(counts.items(), key=lambda kv: -kv[1])), file=sys.stderr)
for e in errors:
    print(e)
print(f"{len(errors)} problem(s)", file=sys.stderr)
sys.exit(1 if errors else 0)
PY
