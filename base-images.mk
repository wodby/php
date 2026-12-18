# Base image inputs shared by local builds and CI. Updated by wodby/images.
# Each digest identifies the complete multi-platform image index.
BASE_IMAGE_REPOSITORY := php
BASE_IMAGE_VERSION_SUFFIX := -fpm-alpine

BASE_IMAGE_DIGEST_8.2.37-fpm-alpine := sha256:67c68708a0ed6a96f651a25963f45eaa015576e5df8250fb8ff19b388fcebdd8
BASE_IMAGE_DIGEST_8.3.38-fpm-alpine := sha256:d766065c6b5e0c3bb3df3eee52866742c507d5477ef9c1ea74f64b4945c8ccec
BASE_IMAGE_DIGEST_8.4.29-fpm-alpine := sha256:59e30273cbfe476a1f9aa44a99f5ea7f4b121d1fb5879dad4d0440d331692e58
BASE_IMAGE_DIGEST_8.5.14-fpm-alpine := sha256:4507451ecf88b13d3b00819654ed6e76e296253f618a8d84404761dcf8385a63
BASE_IMAGE_DIGEST_8.6.1-fpm-alpine := sha256:16ae0ab4787a02eded7aaaff2d8d77ced9a44b7d78b37e313ac81c275d4653d2

# Fail before building when a version or variant has no reviewed pin.
BASE_IMAGE = $(BASE_IMAGE_REPOSITORY):$(BASE_IMAGE_TAG)@$(or $(BASE_IMAGE_DIGEST_$(BASE_IMAGE_TAG)),$(error No base image digest for $(BASE_IMAGE_REPOSITORY):$(BASE_IMAGE_TAG); update base-images.mk))
