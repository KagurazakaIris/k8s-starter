sudo -E sealos run labring/kubernetes:v1.29.0 labring/helm:v3.14.0 labring/calico:v3.27.4 \
      --masters 192.168.4.112,192.168.4.113,192.168.4.114 \
      --nodes 192.168.4.115,192.168.4.116,192.168.4.117 \
      --user iris \
      --pk /home/iris/k8s-infra/k8s \
      --env controlPlaneEndpoint=192.168.4.100:6443 \
      --force