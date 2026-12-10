# Base image inputs shared by local builds and CI. Updated by wodby/images.
# Each digest identifies the complete multi-platform image index.
BASE_IMAGE_REPOSITORY := php
BASE_IMAGE_VERSION_SUFFIX := -fpm-alpine

BASE_IMAGE_DIGEST_8.2.36-fpm-alpine := sha256:610fb770810bd22aaa08aa72a00f385042dae6f149078c0b9d65f130f6e757e4
BASE_IMAGE_DIGEST_8.3.37-fpm-alpine := sha256:459420eb7336c362f04cfc5a49ba89f89cc5dc20bce31c0cdc80cf7c218605c5
BASE_IMAGE_DIGEST_8.4.28-fpm-alpine := sha256:ac0640d15ef5955c61ad141e84707fc1a806770a42547407f56e6257eebe817e
BASE_IMAGE_DIGEST_8.5.13-fpm-alpine := sha256:cb7b14ce4f380d9c3785a6a5c88fb1624026bdf6c907c5620605809cc541adc5
BASE_IMAGE_DIGEST_8.6.0-fpm-alpine := sha256:04449e23e7c3dd2efab51369fae9c52a219567808b4134e434479f8b22b147ae

# Fail before building when a version or variant has no reviewed pin.
BASE_IMAGE = $(BASE_IMAGE_REPOSITORY):$(BASE_IMAGE_TAG)@$(or $(BASE_IMAGE_DIGEST_$(BASE_IMAGE_TAG)),$(error No base image digest for $(BASE_IMAGE_REPOSITORY):$(BASE_IMAGE_TAG); update base-images.mk))
