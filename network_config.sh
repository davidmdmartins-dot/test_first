#!/usr/bin/env bash


# -------------------------
# FUNCTIONS

validate_ip() {
    local IP="$1"
    local octet

    IFS='.' read -r -a octets <<< "$IP"

    if [[ ${#octets[@]} -ne 4 ]]; then
        return 1
    fi

    for octet in "${octets[@]}"; do

        if [[ ! "$octet" =~ ^[0-9]+$ ]]; then
            return 1
        fi

        if (( 10#$octet > 255 )); then
            return 1
        fi

    done

    return 0
}


# -------------------------



mapfile -t interfaces < <(
    ip -o link show | awk -F': ' '{print $2}' | sed 's/@.*//'
)

count=${#interfaces[@]}

echo "Foram encontradas $count interfaces de rede:"

for ((i=0; i<count; i++)); do
	if [[ ${interfaces[$i]} == "lo" ]];then
	continue
	fi
    echo "Interface [$i]: ${interfaces[$i]}"
done

echo "Digite o número identificador da interface de rede que deseja configurar:"
read input

case $input in
        ""|*[!0-9]*)
echo "O texto introduzido não é um número válido"
exit 1 ;;
esac

if (( input >= count )); then
    echo "O número introduzido não corresponde a uma interface válida"
    exit 1
fi

echo "Interface selecionada: ${interfaces[$input]}"

echo "Introduza o IP estático que deseja atribuir:"
read -r IP

if validate_ip "$IP"; then
    echo "IP válido: $IP"
else
    echo "Endereço IP inválido!"
    exit 1
fi


echo "Introduza o prefixo da máscara (0-33)"
read MASK
if [[ ! "$MASK" =~ ^[0-9]+$ || "$MASK" -gt 33 ]]; then
	echo "Prefixo de máscara inválido!"
	exit 1
            break
        fi
echo "Máscara válida: $MASK"



echo "Introduza o default-gateway:"
read GATEWAY

echo "Introduza o endereço do servidor DNS primário:"
read DNS1

echo "Introduza o endereço do servidor DNS secundário:"
read DNS2
