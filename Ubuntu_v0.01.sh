#!/bin/bash

#start
echo "################################################################################################"
echo " Procedure to install	Docker	Kubernetes	Helm	CRI	Keepalive 	HAProxy	Security	 		 "
echo "################################################################################################"
#clear existing config files
sudo rm -f /etc/keepalived/keepalived.conf
sudo rm -f /etc/haproxy/haproxy.cfg

#GPG keyupdate
sudo apt-key update

#curl
sudo apt install curl

echo "################################################################################################"
echo "###Docker###"
echo "################################################################################################"
# Docker
sudo apt install -y apt-transport-https ca-certificates curl software-properties-common
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo apt-key add -
sudo add-apt-repository "deb [arch=amd64] https://download.docker.com/linux/ubuntu focal stable"
sudo apt-cache policy docker-ce
sudo apt install -y docker-ce


echo "################################################################################################"
echo "###Kubernetes###"
echo "################################################################################################"
# Kubernetes
#curl -s https://packages.cloud.google.com/apt/doc/apt-key.gpg | sudo apt-key add -
#echo "deb https://apt.kubernetes.io/ kubernetes-xenial main" | sudo tee /etc/apt/sources.list.d/kubernetes.list
#sudo apt update
#sudo apt -y install vim git curl wget kubelet=1.26.3-00 kubeadm=1.26.3-00 kubectl=1.26.3-00
#sudo apt-mark hold kubelet=1.26.3-00 kubeadm=1.26.3-00 kubectl=1.26.3-00
# 1. Update packages and install prerequisites
sudo apt-get update
sudo apt-get install -y apt-transport-https ca-certificates curl
# 2. Download the public signing key for the 1.28 repository
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://pkgs.k8s.io | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
# 3. Add the repository to sources.list.d
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.28/deb/ /' | sudo tee /etc/apt/sources.list.d/kubernetes.list
# 4. Install Components: Install kubelet, kubeadm, and kubectl
sudo apt-get update
sudo apt-get install -y kubelet kubeadm kubectl
# Prevent automatic upgrades
sudo apt-mark hold kubelet kubeadm kubectl
# 5. Verify Installation
kubeadm version
kubectl version --client
# 6. Initialize Cluster (Control Plane) 
#sudo kubeadm init --pod-network-cidr=10.244.0.0/16


echo "################################################################################################"
echo "###Helm###"
echo "################################################################################################"
# Helm
#curl https://baltocdn.com/helm/signing.asc | sudo apt-key add -
#sudo apt-get install apt-transport-https --yes
#echo "deb https://baltocdn.com/helm/stable/debian/ all main" | sudo tee /etc/apt/sources.list.d/helm-stable-debian.list
#sudo apt-get update
#sudo apt-get install helm
# Helm
#curl https://baltocdn.com/helm/signing.asc | sudo apt-key add -
#sudo apt-get install apt-transport-https --yes
#echo "deb https://baltocdn.com/helm/stable/debian/ all main" | sudo tee /etc/apt/sources.list.d/helm-stable-debian.list
#sudo apt-get update
#sudo apt-get install helm
# 1.Update system packages and install prerequisites:
sudo apt-get update
sudo apt-get install curl gpg apt-transport-https --yes
# 2.Add the GPG key for the Helm repository:
curl -fsSL https://packages.buildkite.com/helm-linux/helm-debian/gpgkey | gpg --dearmor | sudo tee /usr/share/keyrings/helm.gpg > /dev/null
# 3.Add the Helm APT repository to your sources list:
echo "deb [signed-by=/usr/share/keyrings/helm.gpg] https://packages.buildkite.com/helm-linux/helm-debian/any/ any main" | sudo tee /etc/apt/sources.list.d/helm-stable-debian.list > /dev/null
# 4. Update your package list and install Helm:
sudo apt-get update
sudo apt-get install helm
# 5. Verify the installation:
helm version


echo "################################################################################################"
echo "###CRI###"
echo "################################################################################################"
#CRI
#sudo rm /etc/containerd/config.toml
#sudo containerd config default | sudo tee /etc/containerd/config.toml
#sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/g' /etc/containerd/config.toml  
#sudo systemctl enable containerd && sudo systemctl enable kubelet && sudo systemctl restart kubelet && sudo systemctl restart containerd
#sudo crictl config --set runtime-endpoint=unix:///run/containerd/containerd.sock --set image-endpoint=unix:///run/containerd/containerd.sock
#nstall containerd.io: Run the following commands to set up the Docker repository and install containerd.io
sudo apt-get update && sudo apt-get install -y ca-certificates curl gnupg
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg
echo "deb [arch="$(dpkg --print-architecture)" signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu "$(. /etc/os-release && echo "$VERSION_CODENAME")" stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update && sudo apt-get install -y containerd.io
#Configure systemd cgroup driver: Generate default configuration and enable SystemdCgroup.
sudo mkdir -p /etc/containerd
sudo rm /etc/containerd/config.toml
sudo containerd config default | sudo tee /etc/containerd/config.toml > /dev/null
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
sudo systemctl enable containerd && sudo systemctl enable kubelet && sudo systemctl restart kubelet && sudo systemctl restart containerd
sudo crictl config --set runtime-endpoint=unix:///run/containerd/containerd.sock --set image-endpoint=unix:///run/containerd/containerd.sock



echo "################################################################################################"
echo "###KeepAlive HAProxy###"
echo "################################################################################################"
#Install Keepalived and HAProxy
#Only do this on the MASTER nodes
sudo apt install haproxy keepalived -y
#sudo echo vrrp_instance VI_1 {	\
#    state MASTER	\
#    interface eth0	\
#    virtual_router_id 51	\
#    priority 100	\
#    advert_int 1	\
#    authentication {	\
#        auth_type PASS	\
#        auth_pass securepassword	\
#    }	\
#    virtual_ipaddress {	\
#        192.168.0.100	\
#    }	\
#}  | sudo tee /etc/keepalived/keepalived.conf
#sudo systemctl restart keepalived





echo "################################################################################################"
echo "###Security###"
echo "################################################################################################"
#Security
# 1. This section disables swap and installs firewalld.
sudo echo -n | sudo tee /etc/selinux/config
sudo swapoff -a && sudo sed -i.bak -r 's/(.+ swap .+)/#\1/' /etc/fstab 
sudo sed -i 's/^SELINUX=enforcing$/SELINUX=permissive/' /etc/selinux/config
sudo apt install firewalld -y
sudo systemctl start firewalld
# 2a. Master Node --- do this only in master node only
sudo firewall-cmd --permanent --add-port=6443/tcp
sudo firewall-cmd --permanent --add-port=2379-2380/tcp
sudo firewall-cmd --permanent --add-port=10250/tcp
sudo firewall-cmd --permanent --add-port=10251/tcp
sudo firewall-cmd --permanent --add-port=10252/tcp
sudo firewall-cmd --permanent --add-port=8443/tcp
sudo firewall-cmd --add-rich-rule='rule protocol value="vrrp" accept' --permanent
sudo firewall-cmd --reload
sudo modprobe br_netfilter
sudo sh -c "echo '1' > /proc/sys/net/bridge/bridge-nf-call-iptables"
sudo sh -c "echo '1' > /proc/sys/net/ipv4/ip_forward"
sudo firewall-cmd --permanent --add-port=10250/tcp
sudo firewall-cmd --permanent --add-port=30000-32767/tcp   
sudo firewall-cmd --reload
sudo modprobe br_netfilter
sudo sh -c "echo '1' > /proc/sys/net/bridge/bridge-nf-call-iptables"
sudo sh -c "echo '1' > /proc/sys/net/ipv4/ip_forward"
# 3. THIS ISNT PERMANENT
sudo iptables -P INPUT ACCEPT
sudo iptables -P FORWARD ACCEPT
sudo iptables -P FORWARD ACCEPT 
sudo iptables -F

# 2b. Worker Node -- do this in worker node only
#sudo firewall-cmd --permanent --add-port=10250/tcp
#sudo firewall-cmd --permanent --add-port=30000-32767/tcp   
#sudo firewall-cmd --reload
#sudo modprobe br_netfilter
#sudo sh -c "echo '1' > /proc/sys/net/bridge/bridge-nf-call-iptables"
#sudo sh -c "echo '1' > /proc/sys/net/ipv4/ip_forward"

echo "################################################################################################"
echo "#### Create Cluster ####"
echo "################################################################################################"


echo "#### Cluster Setup"
echo "# 1. Host Entries - For HA"
#Modify the /etc/hosts with your text editor of choice. Modify entries for your number of nodes, hostnames and IPs
sudo echo "10.0.0.200   ip-10-0-0-200.ca-central-1.compute.internal 
10.0.0.86    ip-10-0-0-86.ca-central-1.compute.internal 
10.0.0.87    ip-10-0-0-87.ca-central-1.compute.internal 
10.0.0.60    ip-10-0-0-60.ca-central-1.compute.internal 
10.0.0.35    ip-10-0-0-35.ca-central-1.compute.internal 
10.0.0.40    vip-k8s-master "  | sudo tee -a /etc/keepalived/keepalived.conf

echo "# 2. Configure Keepalived - For HA"
# On each master:
sudo groupadd -r keepalived_script
sudo useradd -r -s /sbin/nologin -g keepalived_script -M keepalived_script
sudo sh -c '> /etc/keepalived/keepalived.conf'
# Edit the empty /etc/keepalived/keepalived.conf and put the following information:
sudo echo "global_defs { 
  #notification_email { # if emailing is desired  
  enable_script_security 
  router_id LVS_DEVEL 
  vrrp_skip_check_adv_addr 
  vrrp_garp_interval 0.001 
  vrrp_gna_interval 0.001 
} 
vrrp_script chk_haproxy { 
  script "/usr/bin/killall -0 haproxy" #"/etc/keepalived/check_apiserver.sh" 
  interval 2 
  weight 2 
}
vrrp_instance haproxy-vip { 
  state MASTER 
  priority 100                   # Priority for SLAVES is 100 and SLAVES 99, 98, ... 
  interface ens5                 # Network card 
  virtual_router_id 60 
  advert_int 1 
  authentication { 
    auth_type PASS 
    auth_pass 1111 
  } 
  unicast_src_ip 10.0.0.241      # The IP address of this machine 
  unicast_peer { 
    10.0.0.15                    # The IP address of peer machines 
    10.0.0.109                   # The IP address of peer machines 
  } 
  virtual_ipaddress { 
    10.0.0.40/24                  # The Virtual IP address 
  } 
  track_script { 
    chk_haproxy 
  } 
}"  | sudo tee -a /etc/keepalived/keepalived.conf
#Note: you will need to change the following (see comments in file above for details):
#Virtual IP address
#unicast_src_ip
#unicast_peer
#priority
#State will become BACKUP for master 2 and 3




echo "#3. Configure HAProxy"
#Backup the configuration first:
sudo cp /etc/haproxy/haproxy.cfg /etc/haproxy/haproxy.cfg-org
sudo echo  "#Remove any lines after the default section (likely won’t be anything to remove) and add:
#--------------------------------------------------------------------- 
# apiserver frontend which proxys to the masters 
#--------------------------------------------------------------------- 
frontend apiserver 
    bind *:8443 
    mode tcp 
    option tcplog 
    default_backend apiserver 
#--------------------------------------------------------------------- 
# round robin balancing for apiserver 
#--------------------------------------------------------------------- 
backend apiserver 
    option httpchk GET /healthz 
    http-check expect status 200 
    mode tcp 
    option ssl-hello-chk 
    balance     roundrobin 
        server ip-10-0-0-87.ca-central-1.compute.internal 10.0.0.87:6443 check 
        server ip-10-0-0-86.ca-central-1.compute.internal 10.0.0.86:6443 check 
        server ip-10-0-0-200.ca-central-1.compute.internal 10.0.0.200:6443 check" | sudo tee -a /etc/haproxy/haproxy.cfg

echo "#restart and Enable Keepalived and HAProxy"
sudo systemctl enable keepalived --now
sudo systemctl enable haproxy --now




echo "#Start Cluster"
kubeadm version
kubectl version --client
sudo kubeadm reset
sudo kubeadm init --pod-network-cidr=192.168.1.0/16
mkdir -p $HOME/.kube
sudo cp /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config
sudo kubectl taint nodes --all node-role.kubernetes.io/master-
#check cluster
kubectl cluster-info
#To verify that your cluster is working,
kubectl get nodes


echo "################################################################################################"
echo "#### Install Calico ####"
echo "################################################################################################"
#Install Calico
