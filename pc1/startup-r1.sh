#!/bin/sh
#ip link set dev eth1 address aa:c1:ab:01:12:01
#ip neighbor add 10.1.12.2 lladdr aa:c1:ab:01:12:02 dev eth1
#ip link set dev eth1 mtu 1500
#ip route del default
# in r1 with new clab
#iptables -t nat -A POSTROUTING -s 172.20.21.0/24 -o eth0 -j RETURN
#iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
sysctl -w net.ipv4.ip_forward=1
sysctl -w net.ipv6.conf.all.forwarding=1
sysctl -w net.ipv6.conf.eth2.accept_ra=0
sysctl -w net.ipv6.conf.eth3.accept_ra=0
/usr/sbin/radvd -C /home/admin/radvd.conf
#/usr/lib/frr/frrinit.sh start
true
