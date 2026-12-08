# Base image inputs shared by local builds and CI. Updated by wodby/images.
# Each digest identifies the complete multi-platform image index.
BASE_IMAGE_REPOSITORY := php
BASE_IMAGE_VERSION_SUFFIX := -fpm-alpine

BASE_IMAGE_DIGEST_8.2.36-fpm-alpine := sha256:610fb770810bd22aaa08aa72a00f385042dae6f149078c0b9d65f130f6e757e4
BASE_IMAGE_DIGEST_8.3.37-fpm-alpine := sha256:459420eb7336c362f04cfc5a49ba89f89cc5dc20bce31c0cdc80cf7c218605c5
BASE_IMAGE_DIGEST_8.4.28-fpm-alpine := sha256:ac0640d15ef5955c61ad141e84707fc1a806770a42547407f56e6257eebe817e
BASE_IMAGE_DIGEST_8.5.13-fpm-alpine := sha256:8d5129b877e1ef1a1a415c0c757c84bb062fd418c0a36c130b97eec6cf2a2d63
BASE_IMAGE_DIGEST_8.6.0-fpm-alpine := sha256:e4efdf7a8eb7a3be7eda712b3d9d91a428adad5fff5dbd32eb8e24b9e3186696

# Fail before building when a version or variant has no reviewed pin.
BASE_IMAGE = $(BASE_IMAGE_REPOSITORY):$(BASE_IMAGE_TAG)@$(or $(BASE_IMAGE_DIGEST_$(BASE_IMAGE_TAG)),$(error No base image digest for $(BASE_IMAGE_REPOSITORY):$(BASE_IMAGE_TAG); update base-images.mk))
