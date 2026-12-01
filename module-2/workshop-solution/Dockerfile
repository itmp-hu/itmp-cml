FROM alpine:latest

# Install networking utilities
RUN apk add --no-cache bash iproute2 iputils-ping traceroute inetutils-telnet openssh

# Default process (keeps the container running)
CMD ["/bin/bash", "-l"]
