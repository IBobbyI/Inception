FROM debian:bookworm

RUN apt-get update -y && \
	apt-get install -y wget \
	php8.2 \
	php-mysql

COPY ./tools/config.sh /

RUN chmod +x /config.sh

CMD ["/config.sh"]
