module "vm" {
  source = "../../modules/vm"

  name                = var.vm_name
  zone                = var.zone
  cores               = var.cores
  memory              = var.memory
  core_fraction       = var.core_fraction
  boot_disk_image_id  = var.boot_disk_image_id
  boot_disk_size      = var.boot_disk_size
  secondary_disk_size = var.secondary_disk_size
  secondary_disk_type = var.secondary_disk_type
  subnet_id           = var.subnet_id
  nat                 = var.nat
  preemptible         = var.preemptible
  ssh_user            = var.ssh_user
  ssh_public_key      = var.ssh_public_key
  labels              = var.labels
}
