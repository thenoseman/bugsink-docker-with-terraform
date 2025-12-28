variable "bugsink_docker_image" {
  type    = string
  default = "bugsink/bugsink"
}

variable "bugsink_docker_image_tag" {
  type    = string
  default = "2.0.6"
}

variable "bugsink_timezone" {
  type    = string
  default = "UTC"
}

variable "bugsink_port" {
  type    = number
  default = 8000
}
