resource "aws_ecr_repository" "bugsink" {
  name = "bugsink"
  tags = {
    Name = "bugsink"
  }
}

resource "null_resource" "bugsink_push_to_ecr" {
  triggers = {
    ecr_repository = aws_ecr_repository.bugsink.arn
    image          = var.bugsink_docker_image_tag
  }

  provisioner "local-exec" {
    command = <<-EOC
      aws ecr get-login-password | docker login --username AWS --password-stdin ${aws_ecr_repository.bugsink.repository_url} 
      docker pull --platform linux/arm64 ${var.bugsink_docker_image}:${var.bugsink_docker_image_tag}
      docker tag ${var.bugsink_docker_image}:${var.bugsink_docker_image_tag} ${aws_ecr_repository.bugsink.repository_url}:${var.bugsink_docker_image_tag}
      docker inspect ${aws_ecr_repository.bugsink.repository_url}:${var.bugsink_docker_image_tag} --format='{{.Architecture}}'
      docker push --platform=linux/arm64 ${aws_ecr_repository.bugsink.repository_url}:${var.bugsink_docker_image_tag}
    EOC
  }

  depends_on = [aws_ecr_repository.bugsink]
}
