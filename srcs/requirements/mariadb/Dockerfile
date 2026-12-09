FROM debian:bookworm

RUN apt update -y \
	&& apt upgrade -y \
	&& apt install -y mariadb-server vim

COPY ./conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf

COPY ./tools/config.sh /tools/config.sh

RUN chmod +x /tools/config.sh

CMD ["bash", "/tools/config.sh"]
