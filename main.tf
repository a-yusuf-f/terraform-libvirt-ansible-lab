terraform {
  required_providers {
    libvirt = {
      source  = "dmacvicar/libvirt"
      version = "~> 0.7.0"
    }
  }
}

provider "libvirt" {
  uri = "qemu:///system"
}

# Storage pool
resource "libvirt_pool" "default" {
  name = "default"
  type = "dir"
  path = "/var/lib/libvirt/images"
}

# Ubuntu image
resource "libvirt_volume" "ubuntu" {
  name   = "ubuntu.qcow2"
  pool   = libvirt_pool.default.name
  source = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
  format = "qcow2"
}

# Cloud-init (SSH access)
resource "libvirt_cloudinit_disk" "commoninit" {
  name = "cloudinit.iso"

  user_data = <<EOF
#cloud-config
users:
  - name: ubuntu
    ssh-authorized-keys:
      - ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDFEsUdnxCYwgZhNEyLWSdkN6jR92AEZlP37IVTzMWBMuYsDpQJkRmOxFOzjCuSxnWF81RyN/+jZPxwBd6Xq+FD41IDjlwntR1Jn72psVX5oAxf7NgbEGX+v5abyyaTEuS94AYQG9MYWzx5mISF4kFWpDMY01fsE/cMDB+XftS/cwvYQEYqio2cN7bfVucSGIax6qbh6mhSPtLJn2kyF692SPwzFh5lbIabjhKCGtCQyOUx+mZI4dghMmhsVkbSwe+nPIhytd6DXl5qInFGziAAcjt3zdMihHHJMKcBh15L2tTPikVIyVJB5kM2hZmScd7sO2BhB76GicgPXNwlBFjpUySjWG9Wwc+ZKgZNYgjgaTvxrU0UTsEHKxu8OcVi8HtOsxl+qsg/eBJDsoI996n5VrIftbjS7UDdY/h+BX2b2gXX/GBVOD6FTsL4Negz0WQ8otdCNew0o3FWms5OfyK/YHUuoVhA5XlWwkRnKRIbNGs+dH6Q5xPMQV07lthqbQ5nB7z4+k3lmy20SDuooSrGOx3gPq/VHHrA3KMXQDb7gcslvSVIDaG728eQJiVtojlhadr5J5V1n4NVejUWddZ6L7UOwHqM5YlK+feH+kPqYHMPTaCRoaAgmW5meR1zOqy33WQ/4TdRFTCEWiKoP79BXR1bN6pjmkjVRzMNgPhGpw== ayusuf@Yusufs-Desktop
    sudo: ALL=(ALL) NOPASSWD:ALL
    shell: /bin/bash
EOF
}

# VM
resource "libvirt_domain" "vm" {
  name   = "terraform-vm"
  memory = 1024
  vcpu   = 1

  disk {
    volume_id = libvirt_volume.ubuntu.id
  }

  cloudinit = libvirt_cloudinit_disk.commoninit.id

  network_interface {
    network_name = "default"
  }
}
