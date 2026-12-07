variable "owner" {
  type        = string
  description = "GitHub user or organization name"
}

variable "repository" {
  type        = string
  description = "GitHub repository name"
}

variable "create_repository" {
  type        = bool
  default     = false
  description = "Create the GitHub repository if true; attach deploy key to existing repo if false"
}

variable "visibility" {
  type        = string
  default     = "private"
  description = "Repository visibility when create_repository = true (private | public)"
}

variable "description" {
  type        = string
  default     = "GitOps repository managed by OpenTofu"
  description = "Repository description when create_repository = true"
}

variable "archive_on_destroy" {
  type        = bool
  default     = true
  description = "Safety net: archive the repository instead of permanently deleting it on tofu destroy"
}

variable "deploy_key_title" {
  type        = string
  default     = "flux-deploy-key"
  description = "Title of the SSH deploy key in GitHub"
}

variable "deploy_key_read_only" {
  type        = bool
  default     = true
  description = "Whether the Flux deploy key is read-only (set false for Flux Image Automation writes)"
}
