#!/bin/sh
set -eu

: "${TT_ADDRESS:?TT_ADDRESS not set (ip:port)}"
: "${TT_HOSTNAME:?TT_HOSTNAME not set}"
: "${TT_USER:?TT_USER not set}"
: "${TT_PASS:?TT_PASS not set}"

CFG="/opt/trusttunnel/client.toml"
EP_IP="$(echo "$TT_ADDRESS" | cut -d: -f1)"
VIA=$(ip route get $EP_IP | head -n1 | sed 's/uid.*//g' | sed 's/.*via//')

/opt/trusttunnel/setup_wizard -m non-interactive \
  -a "$TT_ADDRESS" \
  -n "$TT_HOSTNAME" \
  -c "$TT_USER:$TT_PASS" \
  --settings "$CFG"

sed -i 's/^vpn_mode = .*/vpn_mode = "general"/' "$CFG" || true
sed -i 's/^killswitch_enabled = .*/killswitch_enabled = false/' "$CFG" || true

/opt/trusttunnel/trusttunnel_client -c "$CFG" &
TT_PID=$!

for i in $(seq 1 80); do
  ip link show tun0 >/dev/null 2>&1 && break
  sleep 0.25
done

echo "Configuring routing..."

ip route replace default dev tun0
ip route add $EP_IP via $VIA

if [ -n "${TT_EXPOSE:-}" ]; then
  for ip in $TT_EXPOSE; do
    echo "Exposing $ip via $VIA"
    ip route add $ip via $VIA
  done
fi


echo "TrustTunnel client is running with PID $TT_PID"

echo "ip a:"
ip a

echo "ip ro:"
ip ro


wait "$TT_PID"
