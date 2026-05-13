#!/bin/bash

MODEL=${OLLAMA_MODEL:-llama3:70b}

export OLLAMA_HOST="0.0.0.0:${PORT:-8080}"
ollama serve &
sleep 3

if ! ollama list | grep -q "$MODEL"; then
    echo "Downloading $MODEL (this may take a while)..."
    ollama pull "$MODEL" &
fi

echo ""
echo "======================="
echo " OLLAMA API ACTIVE"
echo "======================="
echo " Endpoint : http://localhost:${PORT:-8080}"
echo " Model    : $MODEL"
echo " Pull     : /api/pull"
echo " Chat     : /api/chat"
echo " Generate : /api/generate"
echo " Size     : ~40GB (model only)"
echo "======================="
echo
echo "Usage:"
echo '  curl http://localhost:'${PORT:-8080}'/api/generate -d '\''{"model":"'$MODEL'","prompt":"Hello"}'\'''
echo

while true; do
    sleep 3600
done
