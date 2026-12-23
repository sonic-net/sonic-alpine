FROM golang:1.26-bookworm

WORKDIR /build

# Install libnl required for genetlink cgo
RUN apt-get update && apt-get install -y libnl-3-dev libnl-genl-3-dev

# Copy go module files
COPY lemming/go.mod lemming/go.sum ./
RUN go mod download

# Copy necessary sources
COPY lemming/dataplane/kernel/ dataplane/kernel/
COPY lemming/dataplane/standalone/pkthandler/ dataplane/standalone/pkthandler/
COPY lemming/dataplane/proto/packetio/ dataplane/proto/packetio/
COPY lemming/proto/forwarding/ proto/forwarding/
COPY lemming/dataplane/forwarding/ dataplane/forwarding/
COPY lemming/dataplane/dplaneopts/ dataplane/dplaneopts/
COPY pkt-handler/main.go dataplane/standalone/pkthandler/main.go

# Build pkthandler
RUN go build -o pkthandler ./dataplane/standalone/pkthandler
