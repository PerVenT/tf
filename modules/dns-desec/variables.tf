# Єдиний DNS Contract (ідентичний у modules/dns-desec і modules/dns-cloudflare)
variable "zone" {
  description = "Ім'я DNS-зони (напр. stage.pervent.dev)"
  type        = string
}

variable "records" {
  description = "Мапа DNS-записів: name (відносно зони: '*', '', 'api'), type (A|AAAA|CNAME|TXT), values, ttl, proxied"
  type = map(object({
    name    = string
    type    = string
    values  = list(string)
    ttl     = optional(number, 3600)
    proxied = optional(bool, false) # ігнорується deSEC (збережено для сумісності контракту з Cloudflare)
  }))
}
