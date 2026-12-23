variable "name" {
  description = "ECR repository name, for example my-app."
  type        = string
}

variable "image_tag_mutability" {
  description = "IMMUTABLE prevents overwriting a tag; MUTABLE allows it."
  type        = string
  default     = "IMMUTABLE"

  validation {
    condition     = contains(["IMMUTABLE", "MUTABLE"], var.image_tag_mutability)
    error_message = "image_tag_mutability must be IMMUTABLE or MUTABLE."
  }
}

variable "max_tagged_images" {
  description = "Maximum number of tagged images to retain."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
