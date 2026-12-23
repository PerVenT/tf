# Провайдер Valodim/desec читає токен зі змінної середовища DESEC_API_TOKEN.
resource "desec_rrset" "this" {
  for_each = var.records

  domain  = var.zone
  subname = each.value.name
  type    = each.value.type
  ttl     = max(each.value.ttl, 3600) # deSEC вимагає мінімальний TTL 3600s
  records = each.value.values
}
