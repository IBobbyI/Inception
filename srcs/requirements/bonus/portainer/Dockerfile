FROM debian:bookworm

ARG PORTAINER_VERSION=2.33.6

RUN apt-get update && \
	apt-get install -y --no-install-recommends \
		ca-certificates \
		curl \
		tar && \
	curl -L \
		"https://github.com/portainer/portainer/releases/download/${PORTAINER_VERSION}/portainer-2.33.6-linux-amd64.tar.gz" \
		-o /tmp/portainer.tar.gz && \
	mkdir /opt/portainer && \
	tar -xzf /tmp/portainer.tar.gz -C /opt/portainer --strip-components=1 && \
	rm -f /tmp/portainer.tar.gz && \
	apt-get clean && \
	rm -rf /var/lib/apt/lists/*

EXPOSE 9443

ENTRYPOINT ["/opt/portainer/portainer"]
