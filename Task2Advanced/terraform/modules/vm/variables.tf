variable "name" {
  description = "Имя виртуальной машины"
  type        = string
}

variable "zone" {
  description = "Зона доступности для размещения ВМ (например, ru-central1-a)"
  type        = string
}

variable "cores" {
  description = "Количество vCPU ядер"
  type        = number
}

variable "memory" {
  description = "Объём RAM в гигабайтах"
  type        = number
}

variable "core_fraction" {
  description = "Базовая производительность vCPU в процентах (5, 20, 50, 100)"
  type        = number
  default     = 100
}

variable "platform_id" {
  description = "Платформа ВМ (standard-v1, standard-v2, standard-v3)"
  type        = string
  default     = "standard-v3"
}

variable "boot_disk_image_id" {
  description = "ID образа для загрузочного диска"
  type        = string
}

variable "boot_disk_size" {
  description = "Размер загрузочного диска в ГБ"
  type        = number
  default     = 20
}

variable "boot_disk_type" {
  description = "Тип загрузочного диска (network-hdd, network-ssd, network-ssd-nonreplicated)"
  type        = string
  default     = "network-hdd"
}

variable "secondary_disk_size" {
  description = "Размер дополнительного (подключаемого) диска в ГБ"
  type        = number
}

variable "secondary_disk_type" {
  description = "Тип дополнительного диска"
  type        = string
  default     = "network-hdd"
}

variable "subnet_id" {
  description = "ID подсети, к которой будет подключена ВМ"
  type        = string
}

variable "nat" {
  description = "Выдавать ли публичный IPv4-адрес ВМ"
  type        = bool
  default     = false
}

variable "ssh_user" {
  description = "Имя пользователя для SSH-доступа"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "Публичный SSH-ключ для доступа к ВМ"
  type        = string
}

variable "labels" {
  description = "Метки (labels), присваиваемые ресурсам"
  type        = map(string)
  default     = {}
}

variable "preemptible" {
  description = "Создавать ли прерываемую (preemptible) ВМ"
  type        = bool
  default     = false
}
