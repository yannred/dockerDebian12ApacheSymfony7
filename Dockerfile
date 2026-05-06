ARG PHP_VERSION=8.4
ARG DEBIAN_CODENAME=trixie
ARG PHP_IMAGE=php:${PHP_VERSION}-apache-${DEBIAN_CODENAME}

FROM ${PHP_IMAGE} AS base

ENV APACHE_DOCUMENT_ROOT=/home/web/public \
    TZ=Europe/Paris \
    PHP_CHARSET=utf-8 \
    DEBIAN_FRONTEND=noninteractive

# Apache + PHP base configuration shared by dev/prod targets.
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf \
    && sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf \
    && a2enmod rewrite \
    && mv "$PHP_INI_DIR/php.ini-development" "$PHP_INI_DIR/php.ini" \
    && pear config-set php_ini /usr/local/etc/php/php.ini \
    && pecl config-set php_ini /usr/local/etc/php/php.ini

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        cron \
        curl \
        gettext \
        git \
        libbz2-dev \
        libcurl4-openssl-dev \
        libicu-dev \
        libmagickwand-dev \
        libpng-dev \
        libssh2-1 \
        libssh2-1-dev \
        libssl-dev \
        libxml2-dev \
        libxslt-dev \
        libyaml-dev \
        libzip-dev \
        locales \
        mariadb-client \
        pdftk \
        unzip \
        zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

RUN docker-php-ext-configure gd --with-jpeg --with-freetype \
    && docker-php-ext-configure intl \
    && docker-php-ext-install -j"$(nproc)" \
        bcmath \
        bz2 \
        calendar \
        curl \
        exif \
        gd \
        gettext \
        intl \
        mysqli \
        pcntl \
        pdo_mysql \
        shmop \
        soap \
        sockets \
        sysvmsg \
        sysvsem \
        sysvshm \
        xsl \
        zip \
    && pecl install yaml igbinary \
    && docker-php-ext-enable yaml igbinary

COPY "apache-conf/ports.conf" "/etc/apache2"
COPY "apache-conf/000-default.conf" "/etc/apache2/sites-available"
COPY "php-conf/000-main.ini" "/usr/local/etc/php/conf.d/"
COPY "sh/start.sh" "/usr/local/bin/start.sh"

RUN chmod 755 /usr/local/bin/start.sh \
    && ln -sf /usr/local/bin/php /usr/bin/php \
    && sed -i -e 's/# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen \
    && sed -i -e 's/# fr_FR.UTF-8 UTF-8/fr_FR.UTF-8 UTF-8/' /etc/locale.gen \
    && locale-gen

ENV LC_ALL=fr_FR.UTF-8 \
    LANG=fr_FR.UTF-8 \
    LANGUAGE=fr_FR:fr

WORKDIR /home/web
EXPOSE 80
CMD ["/usr/local/bin/start.sh"]

FROM base AS dev

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        gnupg \
        iproute2 \
        iputils-ping \
        nano \
        nodejs \
        npm \
        vim \
        wget \
    && rm -rf /var/lib/apt/lists/*

RUN pecl install xdebug \
    && docker-php-ext-enable xdebug

COPY "php-conf/001-xdebug.ini" "/usr/local/etc/php/conf.d/"
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

RUN curl -fsSL https://get.symfony.com/cli/installer | bash \
    && SYMFONY_BIN="$(find /root -type f -path '*/.symfony*/bin/symfony' | head -n 1)" \
    && mv "$SYMFONY_BIN" /usr/local/bin/symfony

FROM base AS prod
