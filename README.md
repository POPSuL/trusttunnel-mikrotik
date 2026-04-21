# TrustTunnel for Mikrotik

### Building

```mikrotik
# Required for cross-build
docker run --rm --privileged tonistiigi/binfmt --install all
make export
```

That will produce `ttclient-arm64.tar` which should be copied into usb-flash.

### Prepare
```mikrotik
# Enable container mode
/system/device-mode/update container=yes

# Add interfaces for container
/interface/veth/add name=veth1 address=172.27.0.2/24 gateway=172.27.0.1
/interface/bridge/add name=containers
/interface/bridge/port add bridge=containers interface=veth1
/ip/address/add address=172.27.0.1/24 interface=containers

# Configure firewall
/ip/firewall/nat/add chain=srcnat action=masquerade src-address=172.27.0.0/24
/ip/firewall/filter/add action=accept chain=forward src-address=172.27.0.0/24
```

### Configure container
```mikrotik
# usb1-part is usb-flash, formatted as ext4
/container/config/set layer-dir=/usb1-part1/ct-layers tmpdir=/usb1-part1/ct-tmp memory-high=128.0MiB

```

### Configure envs
```mikrotik
/container envs add key=TT_ADDRESS list=ttenv value=ENDPOINT_IP:443
/container envs add key=TT_HOSTNAME list=ttenv value=my.endpoint.example
/container envs add key=TT_PASS list=ttenv value=****
/container envs add key=TT_USER list=ttenv value=your_username
# optional, only if you need to route some traffic from CT into Router via internal veth
# /container envs add key=TT_EXPOSE list=ttenv value=192.168.88.0/24
```

### Start CT
```mikrotik
/container add dns=192.168.88.1 envlists=ttenv file=usb1-part1/ttclient-arm64.tar interface=veth1 layer-dir=/usb1-part1/ct-layers root-dir=/usb1-part1/ct-roots/ttclient name=ttclient
/container/start ttclient
```

### Routing
```mikrotik
# Add default route via TT
/ip/route/add check-gateway=ping distance=10 dst-address=0.0.0.0/0 gateway=172.27.0.2 routing-table=TO-TT

# Add rounting mark
/ip/firewall/mangle/add action=mark-routing chain=prerouting dst-address-list=TO-TT new-routing-mark=TO-TT

# populate address list
# /ip/firewall/address-list/add list=TO-TT address=A.B.C.D/E
```
