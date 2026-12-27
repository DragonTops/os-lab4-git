#!/usr/bin/env bash
set -eu
if (( $# != 2 )); then
    echo 'Ошибка: нужны два целых числа' >&2
    exit 1
fi
parse_number() {
    local value=$1 sign=1
    if [[ ! $value =~ ^-?[0-9]{1,9}$ ]]; then
        echo 'Ошибка: допустимы только целые числа до 9 цифр' >&2
        return 2
    fi
    if [[ $value == -* ]]; then sign=-1; value=${value#-}; fi
    printf '%d' "$((sign * 10#$value))"
}
a=$(parse_number "$1")
b=$(parse_number "$2")
echo "Сумма: $((a * b))"
