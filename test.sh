#!/usr/bin/env bash
set -euo pipefail
expect() {
    local actual rc=0 wanted=$1 result=$2
    shift 2
    actual=$(./app_calculator.sh "$@" 2>&1) || rc=$?
    printf '[%s] %s => %s\n' "$rc" "$*" "$actual"
    [[ $rc == "$wanted" && $actual == "$result" ]] || return 1
}
expect 0 'Сумма: 15' 5 10
expect 0 'Сумма: 0' 7 -7
expect 0 'Сумма: 11' 08 3
expect 0 'Сумма: -9' -4 -5
expect 1 'Ошибка: нужны два целых числа' 9
expect 2 'Ошибка: допустимы только целые числа до 9 цифр' 3x 1
