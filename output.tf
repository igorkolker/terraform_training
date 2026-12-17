output "public_ip_vm" {
  value = aws_instance.igor_vm1.public_ip
}

output "vm_state_info" {
  value = aws_instance.igor_vm1.instance_state
}

resource "local_file" "public_ipstore" {
  content  = "this aws dynamic var aws_instance.igor_vm1.public_ip gives ${aws_instance.igor_vm1.public_ip}"
  filename = "${path.module}/igor_vm_ip.txt"
}

# name of vm
output "vm_name" {
  value = aws_instance.igor_vm1.tags

}