locals {
  bugsink_url = "http://${aws_lb.bugsink.dns_name}:${var.bugsink_port}"
}
