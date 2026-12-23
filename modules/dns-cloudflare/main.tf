# Провайдер cloudflare/cloudflare читає токен зі змінної середовища CLOUDFLARE_API_TOKEN.
data "cloudflare_zones" "this" {
  name = var.zone
}

locals {
  # Розгортаємо list(string) values у плоскі записи для cloudflare_dns_record, зберігаючи єдиний контракт із dns-desec
  flat_records = merge([
    for k, r in var.records : {
      for idx, val in r.values :
      "${k}-${idx}" => {
        name    = r.name == "" ? "@" : r.name
        type    = r.type
        value   = val
        ttl     = r.proxied ? 1 : r.ttl
        proxied = r.proxied
      }
    }
  ]...)
}

resource "cloudflare_dns_record" "this" {
  for_each = local.flat_records

  zone_id = data.cloudflare_zones.this.result[0].id
  name    = each.value.name
  type    = each.value.type
  content = each.value.value
  ttl     = each.value.ttl
  proxied = each.value.proxied
}
