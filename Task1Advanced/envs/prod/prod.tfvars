cloud_id  = "b1gXXXXXXXXXXXXXXXXX"
folder_id = "b1gPPPPPPPPPPPPPPPPP"
zone      = "ru-central1-a"

vm_name       = "future20-prod-vm"
cores         = 8
memory        = 16
core_fraction = 100

boot_disk_image_id = "fd8ccf5bvc1ln0b2h7ua"
boot_disk_size     = 80

secondary_disk_size = 200
secondary_disk_type = "network-ssd"

subnet_id   = "e9bBBBBBBBBBBBBBBBBB"
nat         = false
preemptible = false

ssh_user       = "ubuntu"
ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2E...prod-key user@prod"

labels = {
  environment = "prod"
  project     = "future-2-0"
  managed_by  = "terraform"
  criticality = "high"
}
