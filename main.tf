# RSA key of size 4096 bits
resource "tls_private_key" "rsa-4096-igor" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "igor_key_pair" {
  key_name   = var.login_key_name
  public_key = tls_private_key.rsa-4096-igor.public_key_openssh
  depends_on = [tls_private_key.rsa-4096-igor]
}

resource "local_file" "igor_key_pair" {
  content  = tls_private_key.rsa-4096-igor.private_key_pem
  filename = "${path.module}/${var.login_key_name}.pem"
}
resource "aws_instance" "igor_vm1" {
  ami                    = var.aws_ami_id
  instance_type          = var.vm_size
  key_name               = var.login_key_name
  vpc_security_group_ids = [aws_security_group.allow_tls.id]
  depends_on             = [aws_key_pair.igor_key_pair]
  tags = {
    Name = var.vm_name
  }

  provisioner "remote-exec" { inline = ["sudo dnf install httpd -y", "sudo systemctl enable --now httpd"] }
  connection {
    type        = "ssh"
    user        = "ec2-user"
    host        = self.public_ip
    timeout     = "3m"
    private_key = file("${path.module}/${var.login_key_name}.pem")
  }
}
data "aws_vpc" "existing_vpc" {
  id = var.vpc_existing_id
}

resource "aws_security_group" "allow_tls" {
  name   = "allow_tls_${var.vm_name}"
  vpc_id = data.aws_vpc.existing_vpc.id
  tags   = { Name = "security-${var.vm_name}" }
}

resource "aws_vpc_security_group_ingress_rule" "allow_tls_ipv4" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh_ipv4" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "allow_all_out_ipv4" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_out_ipv6" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv6         = "::/0"
  ip_protocol       = "-1"
}

