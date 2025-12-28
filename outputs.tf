output "bugsink_url" {
  value = <<-EOV
    BUGSINK ON AWS
    --------------
    Access your bugsink sandbox at 
    ${local.bugsink_url} 
    using user "admin" and password "${random_string.admin_password.result}"

    Notice that this is an temporary bugsink installation for testing purposes.
    It is not secured by anything but good intentions.
  EOV
}
