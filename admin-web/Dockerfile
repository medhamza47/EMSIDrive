FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
RUN npm run build

# Runs as a non-root user and listens on port 8080.
FROM nginxinc/nginx-unprivileged:1.28-alpine
# API address that receives /api calls, replaced in the template at startup.
ENV API_UPSTREAM=http://api:8080
COPY nginx.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /app/dist/admin-web/browser /usr/share/nginx/html
EXPOSE 8080
