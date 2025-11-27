# Frontend Dockerfile - Angular build + Apache (Debian-based)

# ===== Stage 1: Build Angular app =====
FROM node:22-bookworm AS build

WORKDIR /app

# Copy package descriptors
COPY package.json package-lock.json* ./

# Install dependencies
RUN npm install

# Copy Angular source
COPY angular.json tsconfig*.json ./
COPY src ./src
COPY public ./public

# Build for production (output path determined from angular.json -> dist/farmacia-frontend/browser)
RUN npm run build

# ===== Stage 2: Apache HTTPD serving built Angular app =====
FROM httpd:2.4-bookworm

# Copy built Angular files to Apache htdocs
COPY --from=build /app/dist/farmacia-frontend/browser/ /usr/local/apache2/htdocs/

# Enable SPA routing: fallback all routes to index.html
# We use an .htaccess file and allow overrides in the main config

# Allow .htaccess overrides in the default DocumentRoot
RUN sed -i \
    's#<Directory \"/usr/local/apache2/htdocs/\">#<Directory \"/usr/local/apache2/htdocs/\">\n    AllowOverride All#' \
    /usr/local/apache2/conf/httpd.conf

# Provide .htaccess with SPA rewrite
COPY .docker/apache/.htaccess /usr/local/apache2/htdocs/.htaccess

EXPOSE 80

CMD ["httpd-foreground"]
