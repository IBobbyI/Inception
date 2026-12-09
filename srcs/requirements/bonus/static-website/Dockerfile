FROM debian:bookworm

RUN apt-get update \
	&& apt-get install -y nginx \
	&& rm -rf /var/lib/apt/lists/*

COPY index.html style.css /var/www/html/

RUN chown -R www-data:www-data /var/www/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
