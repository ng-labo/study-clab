#!/bin/bash

# ip link add br-phy type bridge
# ip link set enp5s0 master br-phy
# ip link set br-phy up

if [ "$1" == "start" ]; then
  sudo ip link add veth-host type veth peer name veth-cont
  sudo ip link set veth-host master br-phy
  sudo ip link set veth-host up

  #
  sudo clab deploy -t kappalab-2.yaml
  sudo iptables -t nat -I POSTROUTING 1 -s 172.20.22.2 -d 172.20.21.2 -j RETURN
  sudo ip6tables -t nat -I POSTROUTING 1 -s 2001:172:20:22::2 -d 2001:172:20:21::2 -j RETURN
  sudo ip6tables -I FORWARD 1 -s 2001:172:20:21::/64 -d 2001:172:20:22::/64 -j ACCEPT
  sudo ip route add 172.20.21.0/24 via 192.168.1.203
  if [ -n $PC2IP6ADDR ]; then
  sudo ip -6 route add 2001:172:20:21::/64 via $PC2IP6ADDR
  fi

  while true; do
    sleep 2
    pid=$(sudo docker inspect -f '{{.State.Pid}}' clab-kappa-lab-r2)
    if [ -n "$pid" ];then
      sudo ip link set veth-cont netns $pid
      sudo docker exec clab-kappa-lab-r2 /usr/lib/frr/frrinit.sh start > /dev/null 2>&1
      break
    fi
  done
fi

if [ "$1" == "stop" ]; then
  sudo ip -6 route del 2001:172:20:21::/64
  sudo ip route del 172.20.21.0/24
  sudo iptables -t nat -D POSTROUTING -s 172.20.22.2 -d 172.20.21.2 -j RETURN
  sudo ip6tables -t nat -D POSTROUTING -s 2001:172:20:22::2 -d 2001:172:20:21::2 -j RETURN
  sudo ip6tables -D FORWARD -s 2001:172:20:21::/64 -d 2001:172:20:22::/64 -j ACCEPT
  sudo clab destroy -t kappalab-2.yaml
fi
