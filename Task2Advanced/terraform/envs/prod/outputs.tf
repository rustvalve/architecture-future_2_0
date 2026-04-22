output "vm_id" {
  description = "ID созданной ВМ"
  value       = module.vm.vm_id
}

output "vm_name" {
  description = "Имя созданной ВМ"
  value       = module.vm.vm_name
}

output "vm_fqdn" {
  description = "FQDN ВМ"
  value       = module.vm.vm_fqdn
}

output "internal_ip" {
  description = "Внутренний IP-адрес"
  value       = module.vm.internal_ip
}

output "external_ip" {
  description = "Внешний IP-адрес (если nat включён)"
  value       = module.vm.external_ip
}

output "secondary_disk_id" {
  description = "ID подключаемого диска"
  value       = module.vm.secondary_disk_id
}
