variable "app_image" {
  description = "Docker image for the application"
  type        = string
  default     = "nginx:alpine" # Placeholder until build pipeline pushes image
}
