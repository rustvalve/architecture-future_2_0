variable "cloud_id" {
  description = "ID облака Yandex Cloud"
  type        = string
}

variable "folder_id" {
  description = "ID каталога Yandex Cloud"
  type        = string
}

variable "zone" {
  description = "Зона доступности"
  type        = string
}

variable "vm_name" {
  description = "Имя ВМ"
  type        = string
}

variable "cores" {
  description = "Количество vCPU"
  type        = number
}

variable "memory" {
  description = "RAM в ГБ"
  type        = number
}

variable "core_fraction" {
  description = "Базовая производительность vCPU в %"
  type        = number
}

variable "boot_disk_image_id" {
  description = "ID образа для загрузочного диска"
  type        = string
}

variable "boot_disk_size" {
  description = "Размер загрузочного диска, ГБ"
  type        = number
}

variable "secondary_disk_size" {
  description = "Размер подключаемого диска, ГБ"
  type        = number
}

variable "secondary_disk_type" {
  description = "Тип подключаемого диска"
  type        = string
}

variable "subnet_id" {
  description = "ID подсети"
  type        = string
}

variable "nat" {
  description = "Выдавать ли внешний IP"
  type        = bool
}

variable "preemptible" {
  description = "Прерываемая ли ВМ"
  type        = bool
}

variable "ssh_user" {
  description = "SSH-пользователь"
  type        = string
}

variable "ssh_public_key" {
  description = "Публичный SSH-ключ"
  type        = string
}

variable "labels" {
  description = "Метки ресурсов"
  type        = map(string)
  default     = {}
}
