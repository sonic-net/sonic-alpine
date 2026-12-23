all: pkt-handler

check-docker:
	@if ! docker info >/dev/null 2>&1; then \
		echo "Docker daemon not running. Attempting to start dockerd..."; \
		sudo service docker start >/dev/null 2>&1 || nohup dockerd >/tmp/dockerd.log 2>&1 & \
	fi;
# Wait for docker daemon to come up. Takes 30-45 seconds in trixie
	@wait_for_docker=0; \
	while [ $$wait_for_docker -lt 40 ]; do \
		docker info >/dev/null 2>&1 && break; \
		sleep 3; \
		wait_for_docker=$$((wait_for_docker + 1)); \
	done; \
	echo "Wait of $$((wait_for_docker * 3)) seconds for docker";

pkt-handler: check-docker
	DOCKER_BUILDKIT=1 docker build -f Dockerfile -t lemming-pkthandler:latest ..
	docker rm -f pkthandler-temp 2>/dev/null || true
	docker create --name pkthandler-temp lemming-pkthandler:latest
	docker cp pkthandler-temp:/build/pkthandler ./pkt-handler
	docker rm pkthandler-temp

install:
	install -D ./pkt-handler $(DESTDIR)/usr/bin/pkt-handler
	install -m 644 -D ./lucius-pkthandler.service $(DESTDIR)/lib/systemd/system/lucius-pkthandler.service

clean:
	rm -rf pkt-handler

.PHONY: clean install check-docker
