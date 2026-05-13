#!/bin/bash

TAILSCALE_AUTH_KEY="tskey-auth-k8JCrFbY1T11CNTRL-NiYDjq9ACs3cuZdVLbZus3Zw29Ko61jk"
MODEL=${OLLAMA_MODEL:-llama3:70b}

/usr/sbin/sshd

mkdir -p /var/lib/tailscale /var/run/tailscale /var/cache/tailscale
tailscaled --tun=userspace-networking \
           --state=/var/lib/tailscale/tailscaled.state \
           --socket=/var/run/tailscale/tailscaled.sock &
sleep 5

if ! pgrep -x tailscaled > /dev/null; then
    tailscaled --state=/var/lib/tailscale/tailscaled.state \
               --socket=/var/run/tailscale/tailscaled.sock &
    sleep 5
fi

TS_IP="NOT CONNECTED"
if pgrep -x tailscaled > /dev/null; then
    tailscale --socket=/var/run/tailscale/tailscaled.sock up \
        --authkey="$TAILSCALE_AUTH_KEY" \
        --hostname=ollama \
        --accept-dns=false
    TS_IP=$(tailscale --socket=/var/run/tailscale/tailscaled.sock ip -4)
fi

export OLLAMA_HOST="0.0.0.0:${PORT:-8080}"
ollama serve &
sleep 3

if ! ollama list | grep -q "$MODEL"; then
    echo "Downloading $MODEL in background..."
    nohup ollama pull "$MODEL" > /tmp/ollama-pull.log 2>&1 &
fi

echo ""
echo "======================="
echo " OLLAMA VPS ACTIVE"
echo "======================="
echo " User       : root"
echo " Password   : 2010"
echo " SSH        : ssh root@$TS_IP"
echo " Model      : $MODEL"
echo " API        : http://localhost:${PORT:-8080}"
echo " Chat       : curl http://localhost:${PORT:-8080}/api/chat -d '{\"model\":\"$MODEL\",\"messages\":[{\"role\":\"user\",\"content\":\"hi\"}]}'"
echo "======================="

while true; do
    sleep 3600
done
