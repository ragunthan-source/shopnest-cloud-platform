# Stage 1: Build React static assets
FROM node:20-alpine AS builder

WORKDIR /app

COPY package.json ./
RUN npm install --silent

COPY public/ ./public/
COPY src/ ./src/

ENV NODE_ENV=production
RUN npm run build

# Stage 2: Hardened unprivileged Nginx runtime
FROM nginxinc/nginx-unprivileged:1.27-alpine AS runtime

COPY nginx.conf /etc/nginx/nginx.conf
COPY --from=builder /app/build /usr/share/nginx/html

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
    CMD wget --quiet --tries=1 --spider http://localhost:8080/nginx-health || exit 1

CMD ["nginx", "-g", "daemon off;"]
