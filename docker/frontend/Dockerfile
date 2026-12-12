# ==========================================
# STAGE 1: BUILD REACT APPLICATION
# ==========================================

FROM node:20-alpine AS build

WORKDIR /app

COPY application/frontend/package*.json ./

RUN npm ci

COPY application/frontend/ ./

RUN npm run build


# ==========================================
# STAGE 2: NGINX RUNTIME
# ==========================================

FROM nginxinc/nginx-unprivileged:stable-alpine

COPY docker/frontend/nginx.conf \
    /etc/nginx/conf.d/default.conf

COPY --from=build /app/dist \
    /usr/share/nginx/html

EXPOSE 8080

HEALTHCHECK --interval=30s \
    --timeout=5s \
    --start-period=10s \
    --retries=3 \
    CMD wget -q --spider http://127.0.0.1:8080/health || exit 1

CMD ["nginx", "-g", "daemon off;"]