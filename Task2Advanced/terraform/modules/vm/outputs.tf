output "vm_id" {
  description = "Идентификатор созданной виртуальной машины"
  value       = yandex_compute_instance.this.id
}

output "vm_name" {
  description = "Имя созданной виртуальной машины"
  value       = yandex_compute_instance.this.name
}

output "vm_fqdn" {
  description = "FQDN виртуальной машины"
  value       = yandex_compute_instance.this.fqdn
}

output "internal_ip" {
  description = "Внутренний IP-адрес ВМ"
  value       = yandex_compute_instance.this.network_interface.0.ip_address
}

output "external_ip" {
  description = "Внешний IP-адрес ВМ (если nat = true)"
  value       = try(yandex_compute_instance.this.network_interface.0.nat_ip_address, null)
}

output "secondary_disk_id" {
  description = "Идентификатор подключаемого диска"
  value       = yandex_compute_disk.secondary.id
}

output "secondary_disk_name" {
  description = "Имя подключаемого диска"
  value       = yandex_compute_disk.secondary.name
}

output "subnet_id" {
  description = "Идентификатор подсети, к которой подключена ВМ"
  value       = yandex_compute_instance.this.network_interface.0.subnet_id
}
