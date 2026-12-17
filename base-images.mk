# Base image inputs shared by local builds and CI. Updated by wodby/images.
# Each digest identifies the complete multi-platform image index.
BASE_IMAGE_REPOSITORY := php
BASE_IMAGE_VERSION_SUFFIX := -fpm-alpine

BASE_IMAGE_DIGEST_8.2.36-fpm-alpine := sha256:5fc2ea7715c2806e0de114895ecb03ba49090288040fa31aefcf9ec947f9c69c
BASE_IMAGE_DIGEST_8.3.37-fpm-alpine := sha256:c8f8593595e14091f783372428a28841ec77a4604378ebcaaae5c0471af5fe7a
BASE_IMAGE_DIGEST_8.4.28-fpm-alpine := sha256:79111088ee21accdd4e28b7875cfeebc8d944e9c2a79857d1332fb0adc2d3856
BASE_IMAGE_DIGEST_8.5.13-fpm-alpine := sha256:c83323270caaa4ecd6c7289aea40e111bef912f2066a209a52b27bc405555035
BASE_IMAGE_DIGEST_8.6.0-fpm-alpine := sha256:f17ac00fbb1e6f886abecf746a810a99c25883f7959eb6599d56431bd434c0f1

# Fail before building when a version or variant has no reviewed pin.
BASE_IMAGE = $(BASE_IMAGE_REPOSITORY):$(BASE_IMAGE_TAG)@$(or $(BASE_IMAGE_DIGEST_$(BASE_IMAGE_TAG)),$(error No base image digest for $(BASE_IMAGE_REPOSITORY):$(BASE_IMAGE_TAG); update base-images.mk))
