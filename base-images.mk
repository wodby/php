# Base image inputs shared by local builds and CI. Updated by wodby/images.
# Each digest identifies the complete multi-platform image index.
BASE_IMAGE_REPOSITORY := php
BASE_IMAGE_VERSION_SUFFIX := -fpm-alpine

BASE_IMAGE_DIGEST_8.2.37-fpm-alpine := sha256:7460fc302642304985ecf2e9fd905a799fdcd6a935211b82d5df6ed3cd96374d
BASE_IMAGE_DIGEST_8.3.38-fpm-alpine := sha256:779eef7fde7a603888b0942afce243c0162fcd6cee661bda51ee586d9b6af87a
BASE_IMAGE_DIGEST_8.4.29-fpm-alpine := sha256:1e7e20372d19bf7ec8b02a5c55ba38cd779e1566b6eb8e27d783771341aca3d9
BASE_IMAGE_DIGEST_8.5.14-fpm-alpine := sha256:62255a05502384823e12c0bc74adf9b02c18b697c0a3d0d769f649cb2630b3c9
BASE_IMAGE_DIGEST_8.6.1-fpm-alpine := sha256:16ae0ab4787a02eded7aaaff2d8d77ced9a44b7d78b37e313ac81c275d4653d2

# Fail before building when a version or variant has no reviewed pin.
BASE_IMAGE = $(BASE_IMAGE_REPOSITORY):$(BASE_IMAGE_TAG)@$(or $(BASE_IMAGE_DIGEST_$(BASE_IMAGE_TAG)),$(error No base image digest for $(BASE_IMAGE_REPOSITORY):$(BASE_IMAGE_TAG); update base-images.mk))
