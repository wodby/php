# Base image inputs shared by local builds and CI. Updated by wodby/images.
# Each digest identifies the complete multi-platform image index.
BASE_IMAGE_REPOSITORY := php
BASE_IMAGE_VERSION_SUFFIX := -fpm-alpine

BASE_IMAGE_DIGEST_8.2.36-fpm-alpine := sha256:7e2cb8e4ba3953ed366f4f39001ce23598690f34c563b23f86db30fb242279af
BASE_IMAGE_DIGEST_8.3.37-fpm-alpine := sha256:549babadcc4a570e04a84c3741723277968ee5430a38b9e8bf09616aea09e6da
BASE_IMAGE_DIGEST_8.4.28-fpm-alpine := sha256:57e11f3282d8978c74629518f5cce25014e8bd9e82f5d3544ca331950b5573c5
BASE_IMAGE_DIGEST_8.5.13-fpm-alpine := sha256:cb7b14ce4f380d9c3785a6a5c88fb1624026bdf6c907c5620605809cc541adc5
BASE_IMAGE_DIGEST_8.6.0-fpm-alpine := sha256:04449e23e7c3dd2efab51369fae9c52a219567808b4134e434479f8b22b147ae

# Fail before building when a version or variant has no reviewed pin.
BASE_IMAGE = $(BASE_IMAGE_REPOSITORY):$(BASE_IMAGE_TAG)@$(or $(BASE_IMAGE_DIGEST_$(BASE_IMAGE_TAG)),$(error No base image digest for $(BASE_IMAGE_REPOSITORY):$(BASE_IMAGE_TAG); update base-images.mk))
