variable "app_name" {
  description = "Name of the application"
  type        = string
  default     = "simpletimeservice"
}

variable "app_image" {
  description = "Docker image for the application"
  type        = string
}

variable "app_port" {
  description = "Port the application listens on"
  type        = number
  default     = 8080
}

variable "replicas" {
  description = "Number of pod replicas"
  type        = number
  default     = 2
}

variable "enable_fluentbit_sidecar" {
  description = "Whether to attach a Fluentbit sidecar for log forwarding"
  type        = bool
  default     = true
}
