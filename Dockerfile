FROM php:8.2-apache-bookworm

# 1. Install system packages (Stable names for Bookworm)
RUN apt-get update && apt-get install -y \
    unzip \
    libaio1 \
    libaio-dev \
    build-essential \
    wget && \
    docker-php-ext-install pdo pdo_mysql && \
    rm -rf /var/lib/apt/lists/*

# 2. Download and Setup Oracle Instant Client (19.25 LTS)
WORKDIR /opt/oracle
RUN wget https://download.oracle.com/otn_software/linux/instantclient/1925000/instantclient-basic-linux.x64-19.25.0.0.0dbru.zip && \
    wget https://download.oracle.com/otn_software/linux/instantclient/1925000/instantclient-sdk-linux.x64-19.25.0.0.0dbru.zip && \
    unzip -o instantclient-basic-linux.x64-19.25.0.0.0dbru.zip && \
    unzip -o instantclient-sdk-linux.x64-19.25.0.0.0dbru.zip || true && \
    rm *.zip

# 3. Configure Environment
ENV LD_LIBRARY_PATH=/opt/oracle/instantclient_19_25
RUN echo "/opt/oracle/instantclient_19_25" > /etc/ld.so.conf.d/oracle.conf && ldconfig

# 4. Compile OCI8
RUN echo "instantclient,/opt/oracle/instantclient_19_25" | pecl install oci8-3.3.0 && \
    docker-php-ext-enable oci8

# 5. Fix Apache for non-root (Port 8080 & USER www-data)
RUN a2enmod rewrite && \
    echo "Listen 8080" > /etc/apache2/ports.conf && \
    sed -i 's/*:80>/*:8080>/' /etc/apache2/sites-enabled/000-default.conf && \
    # Set the environment specifically for Apache
    echo "SetEnv LD_LIBRARY_PATH /opt/oracle/instantclient_19_25" >> /etc/apache2/conf-enabled/oracle.conf && \
    echo "export LD_LIBRARY_PATH=/opt/oracle/instantclient_19_25" >> /etc/apache2/envvars

# 6. Final Permissions
WORKDIR /var/www/html
COPY ./src /var/www/html/
RUN mkdir -p /var/run/apache2 /var/lock/apache2 /var/log/apache2 && \
    chown -R www-data:www-data /var/run/apache2 /var/lock/apache2 /var/log/apache2

EXPOSE 8080

USER www-data

# Redirect Apache logs to stdout/stderr for Docker logs
RUN ln -sf /dev/stdout /var/log/apache2/access.log && \
    ln -sf /dev/stderr /var/log/apache2/error.log