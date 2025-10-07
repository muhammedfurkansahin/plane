#!/bin/bash

# Plane Production Start Script
# Bu script Plane'i production sunucusunda başlatır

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
echo -e "${GREEN}Plane Production Server${NC}"
echo "=========================="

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

# Docker Compose kontrolü
check_docker_compose() {
    if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
        print_error "Docker Compose yüklü değil. Lütfen Docker Compose'u yükleyin."
        exit 1
    fi
    
    print_success "Docker Compose kontrolü başarılı"
}

# Environment dosyası kontrolü
check_env_file() {
    if [ ! -f "plane.env" ]; then
        print_error "plane.env dosyası bulunamadı!"
        exit 1
    fi
    
    print_success "Environment dosyası bulundu"
}

# Servisleri başlat
start_services() {
    print_info "Plane servisleri başlatılıyor..."
    
    # Docker Compose komutunu belirle
    if command -v docker-compose &> /dev/null; then
        COMPOSE_CMD="docker-compose"
    else
        COMPOSE_CMD="docker compose"
    fi
    
    # Servisleri başlat
    $COMPOSE_CMD --env-file plane.env -f docker-compose.production.yml up -d
    
    if [ $? -eq 0 ]; then
        print_success "Servisler başarıyla başlatıldı!"
        print_info "Plane'e erişim için: http://216.9.225.117:8082"
        print_info "HTTPS erişim için: https://216.9.225.117:4430"
    else
        print_error "Servisler başlatılamadı!"
        exit 1
    fi
}

# Servis durumunu kontrol et
check_services() {
    print_info "Servis durumu kontrol ediliyor..."
    
    # Docker Compose komutunu belirle
    if command -v docker-compose &> /dev/null; then
        COMPOSE_CMD="docker-compose"
    else
        COMPOSE_CMD="docker compose"
    fi
    
    $COMPOSE_CMD --env-file plane.env -f docker-compose.production.yml ps
}

# Ana fonksiyon
main() {
    print_info "Plane Production Server başlatılıyor..."
    
    # Ön kontroller
    check_docker
    check_docker_compose
    check_env_file
    
    # Servisleri başlat
    start_services
    
    # Durum kontrolü
    sleep 10
    check_services
    
    print_success "Plane Production Server başarıyla başlatıldı!"
    print_info "Erişim URL'leri:"
    print_info "  HTTP:  http://216.9.225.117:8082"
    print_info "  HTTPS: https://216.9.225.117:4430"
}

# Script'i çalıştır
main "$@"
