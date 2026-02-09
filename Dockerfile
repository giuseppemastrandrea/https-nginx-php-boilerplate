FROM php:8.2-fpm

# Installiamo le estensioni necessarie per il database
RUN docker-php-ext-install mysqli && docker-php-ext-enable mysqli
