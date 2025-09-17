group "default" {
  targets = ["toolchain"]
}

target "toolchain" {
  dockerfile = "Dockerfile"
  context = "."
  output = ["type=registry"]
  tags = [
    "cr.rp.dev/mazda-toolchain:latest"
  ]
  platforms = ["linux/arm64", "linux/amd64"]
}
