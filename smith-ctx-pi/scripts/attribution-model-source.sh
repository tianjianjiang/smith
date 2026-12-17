#!/usr/bin/env bash

model="${PI_MODEL:-}"
[[ -n "$model" ]] || exit 1
printf 'Pi:%s\n' "$model"
