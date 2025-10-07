#!/bin/bash

# Plane Docker Image Build Script
# Bu script Plane'i Docker image olarak build eder

set -e

# Renkli çıktı için
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logo
echo -e "${BLUE}"
echo "  ____  _            ____  _                           "
echo " |  _ \| |          / ___|| |_ __ _ _ __   ___ ___     "
echo " | |_) | |  _____   \___ \| __/ _\` | '_ \ / __/ _ \    "
echo " |  __/| | |_____|   ___) | || (_| | | | | (_|  __/    "
echo " |_|   |_|          |____/ \__\__,_|_| |_|\___\___|    "
echo -e "${NC}"
echo -e "${GREEN}Plane Docker Image Builder${NC}"
echo "=============================="

# Fonksiyonlar
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Docker kontrolü
check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker yüklü değil. Lütfen Docker'ı yükleyin."
        exit 1
    fi
    
    if ! docker info &> /dev/null; then
        print_error "Docker çalışmıyor. Lütfen Docker'ı başlatın."
        exit 1
    fi
    
    print_success "Docker kontrolü başarılı"
}

# Dockerfile oluştur
create_dockerfile() {
    print_info "Dockerfile oluşturuluyor..."
    
    cat > Dockerfile << 'EOF'
# Multi-stage build for Plane
FROM node:18-alpine AS base

# Install dependencies only when needed
FROM base AS deps
RUN apk add --no-cache libc6-compat
WORKDIR /app

# Install dependencies based on the preferred package manager
COPY package.json yarn.lock* package-lock.json* pnpm-lock.yaml* ./
RUN \
  if [ -f yarn.lock ]; then yarn --frozen-lockfile; \
  elif [ -f package-lock.json ]; then npm ci; \
  elif [ -f pnpm-lock.yaml ]; then yarn global add pnpm && pnpm i --frozen-lockfile; \
  else echo "Lockfile not found." && exit 1; \
  fi

# Rebuild the source code only when needed
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Build the application
RUN npm run build

# Production image, copy all the files and run next
FROM base AS runner
WORKDIR /app

ENV NODE_ENV production

RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

COPY --from=builder /app/public ./public

# Set the correct permission for prerender cache
RUN mkdir .next
RUN chown nextjs:nodejs .next

# Automatically leverage output traces to reduce image size
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

USER nextjs

EXPOSE 3000

ENV PORT 3000
ENV HOSTNAME "0.0.0.0"

CMD ["node", "server.js"]
EOF

    print_success "Dockerfile oluşturuldu"
}

# Docker Compose production dosyası oluştur
create_production_compose() {
    print_info "Production Docker Compose dosyası oluşturuluyor..."
    
    cat > docker-compose.production.yml << 'EOF'
version: '3.8'

services:
  plane-db:
    image: postgres:15-alpine
    container_name: plane-db-prod
    restart: unless-stopped
    environment:
      POSTGRES_DB: ${POSTGRES_DB}
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
    volumes:
      - plane-db-data:/var/lib/postgresql/data
    networks:
      - plane-network
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${POSTGRES_USER} -d ${POSTGRES_DB}"]
      interval: 10s
      timeout: 5s
      retries: 5

  plane-redis:
    image: redis:7-alpine
    container_name: plane-redis-prod
    restart: unless-stopped
    volumes:
      - plane-redis-data:/data
    networks:
      - plane-network
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5

  plane-backend:
    image: makeplane/plane-backend:latest
    container_name: plane-backend-prod
    restart: unless-stopped
    environment:
      - DATABASE_URL=postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@plane-db-prod:5432/${POSTGRES_DB}
      - REDIS_URL=redis://plane-redis-prod:6379
      - SECRET_KEY=${SECRET_KEY}
      - WEB_URL=${WEB_URL}
      - CORS_ALLOWED_ORIGINS=${CORS_ALLOWED_ORIGINS}
      - EMAIL_HOST=${EMAIL_HOST}
      - EMAIL_PORT=${EMAIL_PORT}
      - EMAIL_USERNAME=${EMAIL_USERNAME}
      - EMAIL_PASSWORD=${EMAIL_PASSWORD}
      - EMAIL_FROM=${EMAIL_FROM}
      - EMAIL_USE_TLS=${EMAIL_USE_TLS}
      - EMAIL_USE_SSL=${EMAIL_USE_SSL}
    depends_on:
      plane-db:
        condition: service_healthy
      plane-redis:
        condition: service_healthy
    networks:
      - plane-network
    ports:
      - "${LISTEN_HTTP_PORT:-80}:8000"

  plane-frontend:
    image: makeplane/plane-frontend:latest
    container_name: plane-frontend-prod
    restart: unless-stopped
    environment:
      - NEXT_PUBLIC_API_BASE_URL=${WEB_URL}/api
      - NEXT_PUBLIC_APP_BASE_URL=${WEB_URL}
    depends_on:
      - plane-backend
    networks:
      - plane-network
    ports:
      - "${LISTEN_HTTP_PORT:-80}:3000"

  plane-space:
    image: makeplane/plane-space:latest
    container_name: plane-space-prod
    restart: unless-stopped
    environment:
      - DATABASE_URL=postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@plane-db-prod:5432/${POSTGRES_DB}
      - REDIS_URL=redis://plane-redis-prod:6379
      - SECRET_KEY=${SECRET_KEY}
      - WEB_URL=${WEB_URL}
    depends_on:
      plane-db:
        condition: service_healthy
      plane-redis:
        condition: service_healthy
    networks:
      - plane-network
    ports:
      - "9000:9000"

volumes:
  plane-db-data:
  plane-redis-data:

networks:
  plane-network:
    driver: bridge
EOF

    print_success "Production Docker Compose dosyası oluşturuldu"
}

# Production environment dosyası oluştur
create_production_env() {
    print_info "Production environment dosyası oluşturuluyor..."
    
    cat > production.env << 'EOF'
# Production Database Configuration
POSTGRES_DB=plane_prod
POSTGRES_USER=plane_user
POSTGRES_PASSWORD=secure_password_change_me

# Production Application Configuration
SECRET_KEY=your_production_secret_key_change_me
WEB_URL=https://your-domain.com
CORS_ALLOWED_ORIGINS=https://your-domain.com

# Production Server Configuration
LISTEN_HTTP_PORT=80
LISTEN_HTTPS_PORT=443

# Production Email Configuration
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_USERNAME=your-email@gmail.com
EMAIL_PASSWORD=your-app-password
EMAIL_FROM=noreply@your-domain.com
EMAIL_USE_TLS=true
EMAIL_USE_SSL=false

# Redis Configuration
REDIS_URL=redis://plane-redis-prod:6379

# Database URL (Auto-generated)
DATABASE_URL=postgresql://plane_user:secure_password_change_me@plane-db-prod:5432/plane_prod
EOF

    print_success "Production environment dosyası oluşturuldu"
}

# Docker image build et
build_image() {
    print_info "Plane Docker image build ediliyor..."
    
    # Image tag'i belirle
    IMAGE_TAG="plane-state-management:latest"
    
    # Docker build
    docker build -t $IMAGE_TAG .
    
    if [ $? -eq 0 ]; then
        print_success "Docker image başarıyla build edildi: $IMAGE_TAG"
    else
        print_error "Docker image build edilemedi!"
        exit 1
    fi
}

# Image'ı registry'ye push et
push_image() {
    print_info "Docker image registry'ye push ediliyor..."
    
    # Registry URL'i al
    read -p "Registry URL'i girin (örn: your-registry.com/plane): " REGISTRY_URL
    
    if [ -z "$REGISTRY_URL" ]; then
        print_error "Registry URL'i boş olamaz!"
        exit 1
    fi
    
    # Image'ı tag'le
    docker tag plane-state-management:latest $REGISTRY_URL:latest
    
    # Push et
    docker push $REGISTRY_URL:latest
    
    if [ $? -eq 0 ]; then
        print_success "Docker image başarıyla push edildi: $REGISTRY_URL:latest"
    else
        print_error "Docker image push edilemedi!"
        exit 1
    fi
}

# Ana menü
show_menu() {
    echo ""
    echo "Plane Docker Image Builder"
    echo "=========================="
    echo "1) Dockerfile Oluştur"
    echo "2) Production Dosyaları Oluştur"
    echo "3) Docker Image Build Et"
    echo "4) Image'ı Registry'ye Push Et"
    echo "5) Tümünü Yap (1-4)"
    echo "6) Çıkış"
    echo ""
}

# Ana döngü
main() {
    # Ön kontroller
    check_docker
    
    while true; do
        show_menu
        read -p "Seçiminizi yapın (1-6): " choice
        
        case $choice in
            1)
                create_dockerfile
                ;;
            2)
                create_production_compose
                create_production_env
                ;;
            3)
                build_image
                ;;
            4)
                push_image
                ;;
            5)
                create_dockerfile
                create_production_compose
                create_production_env
                build_image
                print_info "Image'ı registry'ye push etmek ister misiniz? (y/n)"
                read -p "Seçiminiz: " push_choice
                if [ "$push_choice" = "y" ] || [ "$push_choice" = "Y" ]; then
                    push_image
                fi
                ;;
            6)
                print_info "Çıkılıyor..."
                exit 0
                ;;
            *)
                print_error "Geçersiz seçim. Lütfen 1-6 arası bir sayı girin."
                ;;
        esac
        
        echo ""
        read -p "Devam etmek için Enter'a basın..."
    done
}

# Script'i çalıştır
main "$@"
