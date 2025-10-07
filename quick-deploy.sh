#!/bin/bash

# Plane Quick Deployment Script
# Bu script Docker Hub'dan Plane'i hızlıca çalıştırır

set -e

# Renkli çıktı için
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Logo
echo -e "${BLUE}"
echo "  ____  _            ____  _                           "
echo " |  _ \| |          / ___|| |_ __ _ _ __   ___ ___     "
echo " | |_) | |  _____   \___ \| __/ _\` | '_ \ / __/ _ \    "
echo " |  __/| | |_____|   ___) | || (_| | | | | (_|  __/    "
echo " |_|   |_|          |____/ \__\__,_|_| |_|\___\___|    "
echo -e "${NC}"
echo -e "${GREEN}Plane Quick Deployment${NC}"
echo "======================="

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

# Eski container'ları temizle
cleanup_old_containers() {
    print_info "Eski container'lar temizleniyor..."
    
    # Eski plane container'larını durdur ve sil
    docker stop plane-production 2>/dev/null || true
    docker rm plane-production 2>/dev/null || true
    
    print_success "Eski container'lar temizlendi"
}

# Docker image'ı çek
pull_image() {
    print_info "Docker image çekiliyor..."
    
    docker pull mfurkansahin/plane-production:latest
    
    if [ $? -eq 0 ]; then
        print_success "Docker image başarıyla çekildi"
    else
        print_error "Docker image çekilemedi!"
        exit 1
    fi
}

# Container'ı çalıştır
run_container() {
    print_info "Plane container'ı başlatılıyor..."
    
    docker run -d \
        --name plane-production \
        --restart unless-stopped \
        -p 8082:8082 \
        -p 4430:4430 \
        -v plane-data:/app/plane-app \
        mfurkansahin/plane-production:latest
    
    if [ $? -eq 0 ]; then
        print_success "Plane container'ı başarıyla başlatıldı!"
    else
        print_error "Plane container'ı başlatılamadı!"
        exit 1
    fi
}

# Durum kontrolü
check_status() {
    print_info "Container durumu kontrol ediliyor..."
    
    sleep 15
    
    if docker ps | grep -q plane-production; then
        print_success "Plane container'ı çalışıyor!"
        print_info "Erişim URL'leri:"
        print_info "  HTTP:  http://216.9.225.117:8082"
        print_info "  HTTPS: https://216.9.225.117:4430"
        
        # HTTP testi
        print_info "HTTP erişimi test ediliyor..."
        if curl -s -o /dev/null -w "%{http_code}" http://localhost:8082 | grep -q "200"; then
            print_success "HTTP erişimi başarılı!"
        else
            print_error "HTTP erişimi başarısız!"
        fi
    else
        print_error "Plane container'ı çalışmıyor!"
        docker logs plane-production
        exit 1
    fi
}

# Ana fonksiyon
main() {
    print_info "Plane Quick Deployment başlatılıyor..."
    
    # Ön kontroller
    check_docker
    
    # Temizlik
    cleanup_old_containers
    
    # Image çek
    pull_image
    
    # Container çalıştır
    run_container
    
    # Durum kontrolü
    check_status
    
    print_success "Plane başarıyla deploy edildi!"
    echo ""
    print_info "Yönetim komutları:"
    print_info "  Logları görüntüle: docker logs plane-production"
    print_info "  Container durdur: docker stop plane-production"
    print_info "  Container yeniden başlat: docker restart plane-production"
}

# Script'i çalıştır
main "$@"
