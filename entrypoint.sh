#!/bin/bash

echo -e "\e[32m[Pangolin-Docker]\e[0m Container starting..."

watch_dns() {
  while true; do
    # Extract the dynamic 100.x.x.x IP assigned by Pangolin from resolv.conf
    PANGOLIN_DNS=$(grep -m 1 -E '^nameserver 100\.' /etc/resolv.conf | awk '{print $2}')
    
    if [ -n "$PANGOLIN_DNS" ]; then
        FIRST_DNS=$(grep -m 1 '^nameserver' /etc/resolv.conf | awk '{print $2}')
        TOTAL_DNS=$(grep -c '^nameserver' /etc/resolv.conf)
        
        # Force Pangolin DNS as the primary resolver if it's not first or if others exist
        if [ "$FIRST_DNS" != "$PANGOLIN_DNS" ] || [ "$TOTAL_DNS" -gt 1 ]; then
            echo "nameserver $PANGOLIN_DNS" > /etc/resolv.conf
            echo -e "\e[33m[Auto-DNS]\e[0m Fixed DNS to Pangolin gateway: $PANGOLIN_DNS"
        fi
    fi
    sleep 5
  done
}

watch_dns &

# Check for TUN device availability (critical for Podman/Docker NET_ADMIN)
if [ ! -c "/dev/net/tun" ]; then
    echo -e "\e[31m[ERROR]\e[0m /dev/net/tun not found! VPN will fail."
    echo "Ensure 'devices' and 'cap_add' are set in docker-compose.yml." 
fi

echo "--------------------------------------------------------"
echo "  1. Run 'pangolin login' (if not authenticated)"
echo "  2. Run 'pangolin up' to start the tunnel"
echo "--------------------------------------------------------"

exec /bin/bash