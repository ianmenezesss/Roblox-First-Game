#!/bin/sh
# Mostra variáveis globais desconhecidas (função apagada sem querer, nome errado...).
# Uso: sh tests/check_globals.sh   (precisa do luau-analyze no PATH)
luau-analyze src/server/*.lua src/client/*.lua src/shared/*.lua 2>&1 | grep "Unknown global" | grep -v -E "'(game|task|Enum|Instance|UDim2|UDim|Vector2|Vector3|Color3|CFrame|TweenInfo|ColorSequence|ColorSequenceKeypoint|NumberSequence|NumberSequenceKeypoint|NumberRange|Random|warn|workspace|script|tick|BrickColor|DateTime|Font)'"
