variable "host_port" {
  description = "The port on the computer used to reach the API."
  type        = number
  default     = 8080
}

variable "app_image" {
  description = "The locally built application image."
  type        = string
  default     = "conversion-app:1.0"
}
