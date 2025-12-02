#!/bin/bash

# ip link add br-phy type bridge
# ip link set enp47s0 master br-phy
# ip link set br-phy up

if [ "$1" == "start" ]; then
  sudo ip link add veth-host type veth peer name veth-cont
  sudo ip link set veth-host master br-phy
  sudo ip link set veth-host up

  # sudo iptables -t raw -F
  sudo clab deploy -t kappalab-1.yaml
  sudo iptables -t nat -I POSTROUTING 1 -s 172.20.21.2 -d 172.20.22.2 -j RETURN
  sudo ip6tables -t nat -I POSTROUTING 1 -s 2001:172:20:21::2 -d 2001:172:20:22::2 -j RETURN
  sudo ip route add 172.20.22.0/24 via 192.168.1.201
  if [ -n $PC1IP6ADDR ]; then
  sudo ip -6 route add 2001:172:20:22::/64 via $PC1IP6ADDR
  fi

  while true; do
    sleep 2 
    pid=$(sudo docker inspect -f '{{.State.Pid}}' clab-kappa-lab-r1)
    sudo docker exec clab-kappa-lab-r1 /usr/lib/frr/frrinit.sh start > /dev/null 2>&1
    if [ -n "$pid" ];then
      sudo ip link set veth-cont netns $pid
      break
    fi
  done
fi
if [ "$1" == "stop" ]; then
  sudo ip route del 172.20.22.0/24
  sudo ip -6 route del 2001:172:20:22::/64
  sudo iptables -t nat -D POSTROUTING -s 172.20.21.2 -d 172.20.22.2 -j RETURN
  sudo ip6tables -t nat -D POSTROUTING -s 2001:172:20:21::2 -d 2001:172:20:22::2 -j RETURN
  sudo clab destroy -t kappalab-1.yaml
fi
