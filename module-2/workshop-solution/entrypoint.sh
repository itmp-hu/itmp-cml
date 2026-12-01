#!/bin/sh

set -eu

# Read configuration from environment variables
IFACE="${IFACE:-eth0}"
IP_CIDR="${IP_CIDR:-}"
GATEWAY="${GATEWAY:-}"

# remove default IP address
OLDIP=$(ip a ls dev eth0 | awk '/inet/ {print $2}')

ip address del $OLDIP dev eth0

# Configure network if an IP address is provided
if [ -n "$IP_CIDR" ]; then
    ip link set dev "$IFACE" up
    ip addr add "$IP_CIDR" dev "$IFACE"
fi

if [ -n "$GATEWAY" ]; then
    ip route replace default via "$GATEWAY" dev "$IFACE"
fi

# Start the main container process (/bin/bash -l)
exec "$@"
