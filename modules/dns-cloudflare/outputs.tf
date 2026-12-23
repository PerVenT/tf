# Єдиний DNS Contract output
output "fqdns" {
  description = "Мапа ключ запису -> повний FQDN"
  value = {
    for k, r in var.records :
    k => r.name == "" ? var.zone : "${r.name}.${var.zone}"
  }
}
