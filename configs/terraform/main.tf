terraform {
  required_providers {
    proxmox = {
      source  = "telmate/proxmox"
      version = "3.0.2-rc07"
    }
  }
}

provider "proxmox" {
  pm_api_url      = "https://192.168.4.145:8006/api2/json"
  pm_api_token_id = "root@pam!terraform"
  pm_api_token_secret = "aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeee"
  pm_tls_insecure = true
}

# 虚拟机规格定义
locals {
  vm_list = {
    "lb-1"     = { vmid = 301, cpu = 1, mem = 1024, disk = "20G",  ip = "192.168.4.110" }
    "lb-2"     = { vmid = 302, cpu = 1, mem = 1024, disk = "20G",  ip = "192.168.4.111" }
    "master-1" = { vmid = 311, cpu = 2, mem = 4096, disk = "40G",  ip = "192.168.4.112" }
    "master-2" = { vmid = 312, cpu = 2, mem = 4096, disk = "40G",  ip = "192.168.4.113" }
    "master-3" = { vmid = 313, cpu = 2, mem = 4096, disk = "40G",  ip = "192.168.4.114" }
    "worker-1" = { vmid = 321, cpu = 4, mem = 10240, disk = "100G", ip = "192.168.4.115" }
    "worker-2" = { vmid = 322, cpu = 4, mem = 10240, disk = "100G", ip = "192.168.4.116" }
    "worker-3" = { vmid = 323, cpu = 4, mem = 10240, disk = "100G", ip = "192.168.4.117" }
  }
}

resource "proxmox_vm_qemu" "k8s_node" {
  for_each    = local.vm_list
  name        = each.key
  vmid        = each.value.vmid
  target_node = "pve-bigc"
  clone       = "Ubuntu-template-modify"
  full_clone  = true
  os_type = "cloud-init"
  agent = 1
  
  cpu {
    cores   = each.value.cpu
    type    = "host"
    # sockets = 1
  }
  network {
    id     = 0
    model  = "virtio"
    bridge = "vmbr0" # 确保这是你 PVE 上的网桥名称
  }
  serial {
    id   = 0
    type = "socket"
  }
  vga {
    type = "serial0"
  }
  memory  = each.value.mem
  scsihw  = "virtio-scsi-pci"

  disks {
    scsi {
      scsi0 {
        disk {
          size    = each.value.disk
          storage = "local-zfs"
        }
      }
      scsi1 {
        cloudinit {
          storage = "local-zfs"
        }
      }
    }
  }

  # Cloud-init 配置：自动注入 IP 和 SSH Key
  ciuser     = "iris"
  ipconfig0 = "ip=${each.value.ip}/24,gw=192.168.4.1"
  sshkeys = <<EOF
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG21JF/tUKdRTShlvIGb+aHiABgSpWpf0I1sk7mWyKmB ed25519 256-20260302
EOF
}