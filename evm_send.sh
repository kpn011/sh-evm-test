#!/bin/bash

source .env

RANDOM_RECIPIENTS=(
    "0xAb5801a7D398351b8bE11C439e05C5B3259aeC9B"
    "0x1Db3439a222C519ab44bb1144fC28167b4Fa6EE6"
    "0x3fC91A3afd70395Cd496C647d5a6CC9D4B2b7FAD"
)

RANDOM_INDEX=$((RANDOM % ${#RANDOM_RECIPIENTS[@]}))
RECIPIENT=${RANDOM_RECIPIENTS[$RANDOM_INDEX]}

AMOUNT=$(awk -v min=0.0001 -v max=0.001 'BEGIN{srand(); print min+rand()*(max-min)}')

NONCE=$(curl -s -X POST $SEPOLIA_RPC_URL \
    -H "Content-Type: application/json" \
    --data "{\"jsonrpc\":\"2.0\",\"method\":\"eth_getTransactionCount\",\"params\":[\"$SENDER_ADDRESS\",\"latest\"],\"id\":1}" | \
    jq -r '.result')

GAS_PRICE=$(curl -s -X POST $SEPOLIA_RPC_URL \
    -H "Content-Type: application/json" \
    --data "{\"jsonrpc\":\"2.0\",\"method\":\"eth_gasPrice\",\"params\":[],\"id\":1}" | \
    jq -r '.result')

HEX_AMOUNT=$(printf "0x%x" $(echo "$AMOUNT * 10^18" | bc))

TX_OBJECT="{\"from\":\"$SENDER_ADDRESS\",\"to\":\"$RECIPIENT\",\"value\":\"$HEX_AMOUNT\",\"gas\":\"0x5208\",\"gasPrice\":\"$GAS_PRICE\",\"nonce\":\"$NONCE\",\"chainId\":\"0xaa36a7\"}"

SIGNED_TX=$(node -e "
    const ethers = require('ethers');
    const wallet = new ethers.Wallet('$PRIVATE_KEY');
    const tx = $TX_OBJECT;
    console.log(wallet.signTransaction(tx));
")

TX_HASH=$(curl -s -X POST $SEPOLIA_RPC_URL \
    -H "Content-Type: application/json" \
    --data "{\"jsonrpc\":\"2.0\",\"method\":\"eth_sendRawTransaction\",\"params\":[\"$SIGNED_TX\"],\"id\":1}" | \
    jq -r '.result')

echo "Transaction sent: $TX_HASH"
