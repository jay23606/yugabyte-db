#!/bin/bash
# Fails if pgbench.c compound-assigns a floating-point expression to a field of
# ysql_bench_metric_entry, whose fields are C11 atomics. GCC lowers a
# floating-point operand in an atomic compound assignment to a call to
# __atomic_feraiseexcept, which does not link on the gcc 11 (devtoolset-11,
# CentOS 7) toolchain.
# Allowed right-hand sides: an explicit cast "(...)", a bare identifier, or an
# integer literal. Bare identifiers are not type-checked, so a double variable
# assigned without a cast is not caught.

set -u
file="${1:-src/postgres/src/bin/pgbench/pgbench.c}"

bad=$(grep -nE -- 'ysql_bench_metric_entry->[A-Za-z_0-9]+ *[-+*/]= *' "$file" |
  grep -vE -- '[-+*/]= *(\(|[A-Za-z_][A-Za-z_0-9]*;|[0-9]+;)')
if [ -n "$bad" ]; then
  echo "$bad"
  echo "FAIL: $file compound-assigns a floating expression to an atomic metric field (emits __atomic_feraiseexcept)"
  exit 1
fi
echo "OK: no floating-point compound assignment to atomic metric fields in $file"
