group "default" {
  targets = ["toolchain", "libraries"]
}

target "toolchain" {
  platforms = ["linux/arm64", "linux/amd64"]
  dockerfile = "Dockerfile.toolchain"
  context = "."
  output = ["type=registry"]
  tags = [
    "cr.rp.dev/mazda-toolchain:latest"
  ]
}

target "libraries" {
  platforms = ["linux/arm64", "linux/amd64"]
  dockerfile = "Dockerfile.libraries"
  context = "."
  output = ["type=registry"]
  tags = [
    "cr.rp.dev/mazda-dev:latest"
  ]
  contexts = {
    "cr.rp.dev/mazda-toolchain" = "target:toolchain"
  }
}
