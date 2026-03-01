FROM nginx:1.27-alpine

# Drop root privileges
RUN chown -R nginx:nginx /usr/share/nginx/html \
    && chown -R nginx:nginx /var/cache/nginx \
    && chown -R nginx:nginx /var/log/nginx \
    && touch /var/run/nginx.pid \
    && chown nginx:nginx /var/run/nginx.pid

# Optimized nginx config for static serving
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy only static assets
COPY --chown=nginx:nginx ./app /usr/share/nginx/html

# Prevent unnecessary cache layers
RUN find /usr/share/nginx/html -type d -exec chmod 755 {} + \
    && find /usr/share/nginx/html -type f -exec chmod 644 {} +

USER nginx

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
    CMD wget -qO- http://localhost:80/ || exit 1