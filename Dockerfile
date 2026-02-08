FROM eclipse-temurin:25-jre

# Environment variables for runtime configuration
ENV MEMORY=4G

# Set working directory
WORKDIR /opt/hytale

# Copy server artifacts downloaded on the host (Step 5)
COPY server-artifacts/HytaleServer.jar server-artifacts/HytaleServer.aot server-artifacts/Assets.zip ./

# Entrypoint wrapper (optional auto-auth)
COPY entrypoint.sh /opt/hytale/entrypoint.sh
RUN chmod +x /opt/hytale/entrypoint.sh

# Create a non-root user for security
RUN id -u hytale >/dev/null 2>&1 || useradd -m hytale && \
  chown -R hytale:hytale /opt/hytale

USER hytale

# Expose game port (Hytale uses UDP on port 5520)
EXPOSE 5520/udp

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
  CMD pgrep -f "HytaleServer.jar" > /dev/null || exit 1

ENTRYPOINT ["/opt/hytale/entrypoint.sh"]