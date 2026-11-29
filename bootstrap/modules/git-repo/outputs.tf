output "repo_name" {
  description = "Created GitHub repository name."
  value       = github_repository.this.name
}

output "repo_full_name" {
  description = "Full owner/name of the GitHub repository."
  value       = github_repository.this.full_name
}

output "html_url" {
  description = "Web URL of the GitHub repository."
  value       = github_repository.this.html_url
}

output "http_clone_url" {
  description = "HTTPS clone URL of the GitHub repository."
  value       = github_repository.this.http_clone_url
}

output "repo_id" {
  description = "Numeric GitHub repository ID"
  value       = github_repository.this.repo_id
}