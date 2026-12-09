FROM debian:bookworm

RUN apt-get update && \
	apt-get install -y vsftpd bash && \
	rm -rf /var/lib/apt/lists/*

COPY conf/vsftpd.conf /etc/vsftpd.conf
COPY tools/config.sh /config.sh

RUN chmod +x /config.sh

EXPOSE 21 21100-21110

CMD ["/config.sh"]
