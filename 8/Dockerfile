# check=skip=InvalidDefaultArgInFrom

# The Makefile supplies the required digest-pinned BASE_IMAGE argument and
# selects the stage: php (the default) or apache.
ARG PHP_VER
ARG BASE_IMAGE
FROM ${BASE_IMAGE} AS php

LABEL com.wodby.ci.cache="composer"

ARG PHP_DEV
# Only development variants implement the workspace runner contract.
LABEL com.wodby.workspace.contract="${PHP_DEV:+1}"

ARG WODBY_USER_ID=1000
ARG WODBY_GROUP_ID=1000

ENV PHP_DEV="${PHP_DEV}"

ENV APP_ROOT="/var/www/html" \
    CONF_DIR="/var/www/conf" \
    FILES_DIR="/mnt/files"

ENV PATH="${PATH}:/home/wodby/.composer/vendor/bin:${APP_ROOT}/vendor/bin:${APP_ROOT}/bin" \
    SSHD_HOST_KEYS_DIR="/etc/ssh" \
    ENV="/home/wodby/.shrc" \
    \
    GIT_USER_EMAIL="wodby@example.com" \
    GIT_USER_NAME="wodby" \
    \
    PHP_EXTENSIONS_DISABLE='xdebug,xhprof,spx'

ARG TARGETPLATFORM
ARG TARGETARCH

COPY --from=ghcr.io/php/pie:1.6.4-bin@sha256:884a8acc7c2ead5091d93aa584d2af7f339ece214071c0abc80e0dae29093747 /pie /usr/local/bin/pie
COPY install-extensions.sh pie-install.sh /tmp/

# Upgrade inherited packages even when their existing versions satisfy dependencies.
RUN --mount=type=secret,id=composer_auth set -xe; \
    apk upgrade --no-cache; \
    \
    # Delete existing user/group if uid/gid occupied. \
    existing_group=$(getent group "${WODBY_GROUP_ID}" | cut -d: -f1); \
    if [[ -n "${existing_group}" ]]; then delgroup "${existing_group}"; fi; \
    existing_user=$(getent passwd "${WODBY_USER_ID}" | cut -d: -f1); \
    if [[ -n "${existing_user}" ]]; then deluser "${existing_user}"; fi; \
    \
	apk add --update --no-cache shadow; \
	groupadd -g "${WODBY_GROUP_ID}" wodby; \
	useradd  -u "${WODBY_USER_ID}" -m -s /bin/bash -g wodby wodby; \
	adduser wodby www-data; \
	sed -i '/^wodby/s/!/*/' /etc/shadow; \
	\
    apk add --update --no-cache -t .wodby-php-run-deps \
        p7zip \
        bash \
        brotli-libs \
        ca-certificates \
        ca-certificates-bundle \
        c-client \
        curl \
        fcgi \
        findutils \
        freetype \
        git \
        gmp \
        gzip \
        icu-libs \
        icu-data-full \
        imagemagick \
        imagemagick-heic \
        imagemagick-jpeg \
        imagemagick-pdf \
        imagemagick-svg \
        imagemagick-tiff \
        imagemagick-webp \
        jpegoptim \
        less \
        libavif \
        libbz2 \
        libevent \
        libgd \
        libgomp \
        libjpeg-turbo \
        libjpeg-turbo-utils \
        libldap \
        libltdl \
        libmemcached-libs \
        libmcrypt \
        libpng \
        librdkafka \
        libsmbclient \
        libuuid \
        libwebp \
        libxml2 \
        libxslt \
        libzip \
        make \
        mariadb-client \
        mariadb-connector-c \
        msmtp \
        nano \
        oniguruma \
        openssh \
        openssh-client \
        patch \
	    pngquant \
        postgresql-client \
        rabbitmq-c \
        rsync \
        sqlite \
        su-exec \
        sudo \
        tar \
        tidyhtml-libs \
        unzip \
        wget \
        yaml; \
    \
    if [[ -n "${PHP_DEV}" ]]; then \
        apk add --update --no-cache -t .wodby-php-dev-run-deps npm tig tmux ripgrep jq; \
        # Follow npm 12 releases; npm@latest would move to a new major without review.
        npm install --global --prefix /usr npm@12; \
        npm cache clean --force; \
        mkdir -p /usr/local/lib/node_modules /usr/local/bin; \
        chown wodby:wodby /usr/local/lib/node_modules /usr/local/bin; \
        su-exec wodby npm install -g corepack; \
        su-exec wodby corepack enable; \
        su-exec wodby corepack prepare yarn@stable --activate; \
    fi; \
    \
    apk add --update --no-cache -t .wodby-php-build-deps \
        autoconf \
        automake \
        binutils \
        cmake \
        brotli-dev \
        build-base \
        bzip2-dev \
        freetype-dev \
        gd-dev \
        gmp-dev \
        gpg \
        gpg-agent \
        icu-dev \
        imap-dev \
        imagemagick-dev \
        jpeg-dev \
        krb5-dev \
        libavif-dev \
        libevent-dev \
        libgcrypt-dev \
        libjpeg-turbo-dev \
        libmemcached-dev \
        libmcrypt-dev \
        libpng-dev \
        librdkafka-dev \
        libtool \
        libwebp-dev \
        libxslt-dev \
        libzip-dev \
        linux-headers \
        oniguruma-dev \
        openldap-dev \
        openssl-dev \
        pcre-dev \
        postgresql-dev \
        rabbitmq-c-dev \
        samba-dev \
        sqlite-dev \
        tidyhtml-dev \
        unixodbc-dev \
        yaml-dev \
        zlib-dev; \
    \
    # Alpine 3.25 ships fortify-headers 3.0.2, where vsprintf/sprintf use \
    # __bos(__s, 2) (minimum object size across branches) instead of __bos(__s, 0) \
    # (maximum object size, as in glibc and earlier fortify-headers; introduced \
    # by jvoisin/fortify-headers#88). Under GCC's default _FORTIFY_SOURCE=2, \
    # conditionally sized buffers such as Xdebug's xdebug_nanotime_to_chars() \
    # evaluate to the smaller branch and trap at runtime (SIGILL on amd64, \
    # SIGTRAP on arm64). Restore __bos(__s, 0) for build-time fortification; \
    # fortify-headers is purged with .wodby-php-build-deps. \
    if grep -q 'size_t __b = __bos(__s, 2);' /usr/include/fortify/stdio.h; then \
        sed -i '/size_t __b = __bos(__s, 2);/,/if (__b) {/ { s/size_t __b = __bos(__s, 2);/size_t __b = __bos(__s, 0);/; s/if (__b) {/if (__b != (size_t)-1) {/; }' /usr/include/fortify/stdio.h; \
    fi; \
    \
    update-ca-certificates; \
    \
    # Microsoft ODBC driver for SQL Server \
    fetch_ms() { \
        url="$1"; \
        out="$2"; \
        max_attempts=5; \
        attempt=1; \
        while [[ "${attempt}" -le "${max_attempts}" ]]; do \
            echo "Downloading ${url} -> ${out} (attempt ${attempt}/${max_attempts})"; \
            rm -f "${out}"; \
            set +e; \
            wget -qO "${out}" "${url}"; \
            rc=$?; \
            set -e; \
            if [[ "${rc}" -eq 0 ]]; then \
                return 0; \
            fi; \
            echo "wget failed with exit code ${rc} for ${url} on attempt ${attempt}/${max_attempts}"; \
            if [[ "${attempt}" -lt "${max_attempts}" ]]; then \
                sleep_for=$((attempt * 2)); \
                echo "Retrying in ${sleep_for}s"; \
                sleep "${sleep_for}"; \
                attempt=$((attempt + 1)); \
                continue; \
            fi; \
            echo "Giving up after ${max_attempts} attempts for ${url}"; \
            exit "${rc}"; \
        done; \
    }; \
    fetch_ms "https://download.microsoft.com/download/ade174b7-8cea-4543-91a6-c33ae320c2f0/msodbcsql18_18.7.1.1-1_${TARGETARCH}.apk" "msodbcsql18_18.7.1.1-1_${TARGETARCH}.apk"; \
    fetch_ms "https://download.microsoft.com/download/ade174b7-8cea-4543-91a6-c33ae320c2f0/msodbcsql18_18.7.1.1-1_${TARGETARCH}.sig" "msodbcsql18_18.7.1.1-1_${TARGETARCH}.sig"; \
    fetch_ms "https://download.microsoft.com/download/a5dcc5e7-6124-49d3-8df4-48d738a0e784/mssql-tools18_18.7.1.1-1_${TARGETARCH}.apk" "mssql-tools18_18.7.1.1-1_${TARGETARCH}.apk"; \
    fetch_ms "https://download.microsoft.com/download/a5dcc5e7-6124-49d3-8df4-48d738a0e784/mssql-tools18_18.7.1.1-1_${TARGETARCH}.sig" "mssql-tools18_18.7.1.1-1_${TARGETARCH}.sig"; \
    fetch_ms "https://packages.microsoft.com/keys/microsoft.asc" "microsoft.asc"; \
    gpg --import microsoft.asc; \
    rm microsoft.asc; \
    gpg --verify "msodbcsql18_18.7.1.1-1_${TARGETARCH}.sig" "msodbcsql18_18.7.1.1-1_${TARGETARCH}.apk"; \
    gpg --verify "mssql-tools18_18.7.1.1-1_${TARGETARCH}.sig" "mssql-tools18_18.7.1.1-1_${TARGETARCH}.apk"; \
    apk add --allow-untrusted --no-interactive "msodbcsql18_18.7.1.1-1_${TARGETARCH}.apk"; \
    apk add --allow-untrusted --no-interactive "mssql-tools18_18.7.1.1-1_${TARGETARCH}.apk"; \
    ln -sfnv /opt/mssql-tools*/bin/* /usr/bin; \
    rm ./*.apk ./*.sig; \
    \
    # Install redis-cli. \
    apk add --update --no-cache redis; \
    mv /usr/bin/redis-cli /tmp/; \
    apk del --purge redis; \
    deluser redis; \
    mv /tmp/redis-cli /usr/bin; \
    \
    # Download helper scripts. \
    gotpl_url="https://github.com/wodby/gotpl/releases/latest/download/gotpl-${TARGETPLATFORM/\//-}.tar.gz"; \
    wget -qO- "${gotpl_url}" | tar xz --no-same-owner -C /usr/local/bin; \
    git clone https://github.com/wodby/alpine /tmp/alpine; \
    cd /tmp/alpine; \
    latest=$(git describe --abbrev=0 --tags); \
    git checkout "${latest}"; \
    mv /tmp/alpine/bin/* /usr/local/bin; \
    \
    docker-php-source extract; \
    cp /usr/src/php/php.ini-production "${PHP_INI_DIR}/php.ini"; \
    \
    NPROC=$(getconf _NPROCESSORS_ONLN); \
    if [[ "${PHP_VERSION:0:3}" == "8.2" || "${PHP_VERSION:0:3}" == "8.3" ]]; then \
      docker-php-ext-configure ftp --with-openssl-dir=/usr; \
    else \
      docker-php-ext-configure ftp --with-ftp-ssl=/usr; \
    fi; \
    # The official PHP 8.6 images no longer compile mbstring in; build it where it is missing.
    docker-php-ext-install "-j${NPROC}" \
        $(php -m | grep -qx mbstring || echo 'mbstring') \
        bcmath \
        bz2 \
        calendar \
        exif \
        ftp \
        gmp \
        intl \
        ldap \
        mysqli \
        $(test "${PHP_VERSION:0:3}" != "8.5" -a "${PHP_VERSION:0:3}" != "8.6" && echo 'opcache') \
        pcntl \
        pdo_mysql \
        pdo_pgsql \
        pgsql \
        soap \
        sockets \
        sysvmsg \
        sysvsem \
        sysvshm \
        tidy \
        xsl \
        zip; \
    \
    # GD \
    docker-php-ext-configure gd \
                --with-external-gd \
                --with-webp \
                --with-freetype \
                --with-avif \
                --with-jpeg; \
    docker-php-ext-install "-j${NPROC}" gd; \
    \
    if [[ "${PHP_VERSION:0:3}" == "8.2"  || "${PHP_VERSION:0:3}" == "8.3" ]]; then \
        PHP_OPENSSL=yes docker-php-ext-configure imap \
            --with-kerberos \
            --with-imap-ssl; \
        docker-php-ext-install "-j${NPROC}" imap; \
    fi; \
    bash /tmp/install-extensions.sh; \
    \
    # Enable what install-extensions.sh built: a few extensions have no release for every
    # PHP version, and tests/php_modules checks the exact module list for each one.
    ext_dir=$(php-config --extension-dir); \
    for module in apcu amqp ast ds event grpc igbinary imagick imap memcached mongodb oauth opentelemetry pdo_sqlsrv pcov protobuf rdkafka redis smbclient sqlsrv uploadprogress uuid xdebug xhprof yaml; do \
        if [[ -f "${ext_dir}/${module}.so" ]]; then docker-php-ext-enable "${module}"; fi; \
    done; \
    \
    # Event extension should be loaded after sockets. \
    # http://osmanov-dev-notes.blogspot.com/2013/07/fixing-php-start-up-error-unable-to.html \
    if [[ -f /usr/local/etc/php/conf.d/docker-php-ext-event.ini ]]; then \
        mv /usr/local/etc/php/conf.d/docker-php-ext-event.ini /usr/local/etc/php/conf.d/z-docker-php-ext-event.ini; \
    fi; \
    \
    # NewRelic extension and agent. The agent has no PHP 8.6 support yet: wodby/php#274. \
    if [[ "${PHP_VERSION:0:3}" != "8.6" ]]; then \
        newrelic_url="https://download.newrelic.com/php_agent/release/"; \
        mkdir -p /tmp/newrelic; \
        wget -q -r -nd --no-parent -P /tmp/newrelic -A 'newrelic-php5-*-linux-musl.tar.gz' "${newrelic_url}"; \
        tar -xzf /tmp/newrelic/newrelic-php*.tar.gz --strip=1 -C /tmp/newrelic; \
        export NR_INSTALL_SILENT=true; \
        export NR_INSTALL_USE_CP_NOT_LN=true; \
        bash /tmp/newrelic/newrelic-install install; \
        rm -f /usr/local/etc/php/conf.d/newrelic.ini; \
        mkdir -p /var/log/newrelic/; \
        chown -R www-data:www-data /var/log/newrelic/; \
        chmod -R 775 /var/log/newrelic/; \
    else \
        echo newrelic >> "${PHP_INI_DIR}/unavailable-extensions"; \
    fi; \
    \
    # Brotli extension. \
    brotli_ext_ver="0.21.1"; \
    mkdir -p /usr/src/php/ext/brotli; \
    brotli_url="https://github.com/kjdev/php-ext-brotli/archive/refs/tags/${brotli_ext_ver}.tar.gz"; \
    wget -qO- "${brotli_url}" | tar xz --strip-components=1 -C /usr/src/php/ext/brotli; \
    docker-php-ext-configure brotli --with-libbrotli; \
    docker-php-ext-install "-j${NPROC}" brotli; \
    \
    # SPX extension. Its releases support PHP up to 8.5: wodby/php#274. \
    if [[ "${PHP_VERSION:0:3}" != "8.6" ]]; then \
        spx_ext_ver="0.4.22"; \
        mkdir -p /usr/src/php/ext/spx; \
        spx_url="https://github.com/NoiseByNorthwest/php-spx/archive/refs/tags/v${spx_ext_ver}.tar.gz"; \
        wget -qO- "${spx_url}" | tar xz --strip-components=1 -C /usr/src/php/ext/spx; \
        docker-php-ext-configure spx; \
        docker-php-ext-install "-j${NPROC}" spx; \
    else \
        echo spx >> "${PHP_INI_DIR}/unavailable-extensions"; \
    fi; \
    \
    wget -qO- https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer; \
    \
    # Install the maintained Walter fork for the target architecture.
    walter_ver="1.5.2"; \
    walter_archive="walter_${walter_ver}_linux_${TARGETARCH}.tar.gz"; \
    walter_url="https://github.com/wodby/walter/releases/download/${walter_ver}"; \
    wget -q "${walter_url}/${walter_archive}" "${walter_url}/checksums.txt"; \
    grep "  ${walter_archive}$" checksums.txt > walter.sha256; \
    test -s walter.sha256; \
    sha256sum -c walter.sha256; \
    tar xzf "${walter_archive}" -C /usr/local/bin walter; \
    rm "${walter_archive}" checksums.txt walter.sha256; \
    \
    { \
        echo 'export PS1="\u@$(hostname):\w $ "'; \
        # Make sure PATH is the same for ssh sessions. \
        echo "export PATH=\"\$HOME/.local/bin:${PATH}\""; \
    } | tee /home/wodby/.shrc; \
    \
    cp /home/wodby/.shrc /home/wodby/.bashrc; \
    cp /home/wodby/.shrc /home/wodby/.bash_profile; \
    \
    { \
        echo "Defaults secure_path=\"$PATH\""; \
        echo 'Defaults env_keep += "APP_ROOT FILES_DIR"' ; \
        \
        if [[ -n "${PHP_DEV}" ]]; then \
            echo 'wodby ALL=(root) NOPASSWD:SETENV:ALL'; \
        else \
            echo -n 'wodby ALL=(root) NOPASSWD:SETENV: ' ; \
            echo -n '/usr/local/bin/files_chmod, ' ; \
            echo -n '/usr/local/bin/files_chown, ' ; \
            echo -n '/usr/local/bin/files_sync, ' ; \
            echo -n '/usr/local/bin/gen_ssh_keys, ' ; \
            echo -n '/usr/local/bin/init_container, ' ; \
            echo -n '/usr/local/bin/migrate, ' ; \
            echo -n '/usr/local/sbin/php-fpm, ' ; \
            echo -n '/usr/sbin/sshd, ' ; \
            echo '/usr/sbin/crond' ; \
        fi; \
    } | tee /etc/sudoers.d/wodby; \
    \
    echo "TLS_CACERTDIR /etc/ssl/certs/" >> /etc/openldap/ldap.conf; \
    \
    install -o wodby -g wodby -d \
        "${APP_ROOT}" \
        "${CONF_DIR}" \
        /home/wodby/.ssh; \
    \
    install -o www-data -g www-data -d \
        "${FILES_DIR}/public" \
        "${FILES_DIR}/private" \
        "${FILES_DIR}/sessions" \
        "${FILES_DIR}/xhprof" \
        "${FILES_DIR}/xdebug" \
        "${FILES_DIR}/spx" \
        /home/www-data/.ssh; \
    \
    touch /etc/msmtprc; \
    chmod -R 775 "${FILES_DIR}"; \
    chown -R wodby:wodby \
        "${PHP_INI_DIR}/conf.d" \
        /usr/local/etc/php-fpm.d \
        /etc/msmtprc \
        /etc/my.cnf.d \
        /home/wodby/.[^.]*; \
    \
    touch /etc/ssh/sshd_config /etc/gitconfig; \
    chown wodby: /etc/ssh/sshd_config /etc/gitconfig; \
    chown wodby:wodby /usr/local/bin/ /usr/local/bin/composer; \
    \
    rm /etc/crontabs/root; \
    # deprecated: remove in favor of bind mounts. \
    touch /etc/crontabs/www-data; \
    chown root:www-data /etc/crontabs/www-data; \
    chmod 660 /etc/crontabs/www-data; \
    \
    if [[ -z "${PHP_DEV}" ]]; then \
        strip --strip-debug "$(php-config --extension-dir)"/*.so; \
        docker-php-source delete; \
        rm -rf /usr/src/; \
    fi; \
    \
    su-exec wodby composer clear-cache; \
    apk del --purge .wodby-php-build-deps; \
    \
    rm -rf \
        /usr/include/php \
        /usr/lib/php/build \
        /tmp/* \
        /root/.composer \
        /var/cache/apk/*


USER wodby

WORKDIR ${APP_ROOT}
EXPOSE 9000

COPY templates /etc/gotpl/
COPY profile.d /etc/profile.d/
COPY docker-entrypoint.sh /
COPY bin /usr/local/bin/
COPY init /docker-entrypoint-init.d/

ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["sudo", "-E", "php-fpm"]

# PHP-FPM with Apache in front of it in the same container. Apache serves the
# application's static files and passes PHP scripts to the local PHP-FPM, so
# one image runs an application without a separate web server service.
FROM php AS apache

# The minimum Apache package version from apache-packages.mk. Its updates are
# what rebuild this variant when Alpine ships a new Apache release.
ARG APACHE_PACKAGE_VERSION

USER root

RUN set -xe; \
    test -n "${APACHE_PACKAGE_VERSION}"; \
    apk add --update --no-cache \
        "apache2>=${APACHE_PACKAGE_VERSION}" \
        "apache2-proxy>=${APACHE_PACKAGE_VERSION}"; \
    # The image's own configuration replaces Alpine's defaults. \
    rm -f /etc/apache2/conf.d/*.conf; \
    touch /etc/apache2/vhost.conf; \
    chown wodby:wodby /etc/apache2/httpd.conf /etc/apache2/vhost.conf; \
    install -d -o root -g root /run/apache2; \
    echo 'wodby ALL=(root) NOPASSWD:SETENV: /usr/sbin/httpd' > /etc/sudoers.d/wodby-apache

USER wodby

EXPOSE 80

COPY apache/templates /etc/gotpl/apache/
COPY apache/bin /usr/local/bin/

CMD ["php-fpm-apache"]

# Builds without a target get the PHP-FPM image.
FROM php
