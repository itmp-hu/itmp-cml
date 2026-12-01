FROM alpine:latest

# Install networking utilities
RUN apk add --no-cache bash iproute2 iputils-ping traceroute inetutils-telnet openssh

# Copy initialization script
COPY entrypoint.sh /usr/local/bin/

RUN chmod +x /usr/local/bin/entrypoint.sh

# Execute initialization script at startup
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

# Default process (keeps the container running)
CMD ["/bin/bash", "-l"]
