cloud_id  = "b1gXXXXXXXXXXXXXXXXX"
folder_id = "b1gYYYYYYYYYYYYYYYYY"
zone      = "ru-central1-a"

vm_name       = "future20-dev-vm"
cores         = 2
memory        = 2
core_fraction = 20

# Ubuntu 22.04 LTS (пример; актуальный image_id смотреть в консоли Yandex Cloud)
boot_disk_image_id = "fd8ccf5bvc1ln0b2h7ua"
boot_disk_size     = 20

secondary_disk_size = 10
secondary_disk_type = "network-hdd"

subnet_id   = "e9bXXXXXXXXXXXXXXXXX"
nat         = true
preemptible = true

ssh_user       = "ubuntu"
ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2E...dev-key user@dev"

labels = {
  environment = "dev"
  project     = "future-2-0"
  managed_by  = "terraform"
}
