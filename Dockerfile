FROM nginx:1.29.1-bookworm@sha256:8adbdcb969e2676478ee2c7ad333956f0c8e0e4c5a7463f4611d7a2e7a7ff5dc

# Update packages to fix security vulnerabilities
# Note: CVE-2023-45853 in zlib1g is a false positive - see https://github.com/madler/zlib/issues/868
RUN apt-get update && apt-get upgrade -y \
  && apt-get install -y --no-install-recommends curl \
  && rm -rf /var/lib/apt/lists/*

# Install gomplate (pinned to v4.3.3 to match existing production deployments)
COPY --from=hairyhenderson/gomplate:v4.3.3@sha256:55db623a1e3d620501fbf3ff01753cfde101d9b49fa5ff0132b4a8d0c246c16c /gomplate /bin/gomplate

# Prepare directories for non-root nginx user (using existing nginx user from base image)
# Also remove default nginx config that listens on port 80
RUN mkdir -p /var/log/nginx /var/cache/nginx /var/run \
  && chown -R nginx:nginx /var/log/nginx /var/cache/nginx /var/run /etc/nginx \
  && rm -f /etc/nginx/conf.d/default.conf

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 80 443

# Switch to non-root user
USER nginx

ENTRYPOINT ["/entrypoint.sh"]
