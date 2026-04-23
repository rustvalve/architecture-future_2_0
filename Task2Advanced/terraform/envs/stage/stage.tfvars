cloud_id  = "b1gXXXXXXXXXXXXXXXXX"
folder_id = "b1gZZZZZZZZZZZZZZZZZ"
zone      = "ru-central1-b"

vm_name       = "future20-stage-vm"
cores         = 4
memory        = 8
core_fraction = 50

boot_disk_image_id = "fd8ccf5bvc1ln0b2h7ua"
boot_disk_size     = 40

secondary_disk_size = 50
secondary_disk_type = "network-ssd"

subnet_id   = "e9bAAAAAAAAAAAAAAAAA"
nat         = true
preemptible = false

ssh_user       = "ubuntu"
ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2E...stage-key user@stage"

labels = {
  environment = "stage"
  project     = "future-2-0"
  managed_by  = "terraform"
}
