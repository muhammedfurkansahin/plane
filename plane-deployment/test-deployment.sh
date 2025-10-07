#!/bin/bash

# Plane Deployment Test Script
# Bu script Plane'in düzgün çalışıp çalışmadığını test eder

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
echo -e "${GREEN}Plane Deployment Test${NC}"
echo "====================="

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

# Servis durumunu kontrol et
check_services() {
    print_info "Docker servisleri kontrol ediliyor..."
    
    # Docker Compose komutunu belirle
    if command -v docker-compose &> /dev/null; then
        COMPOSE_CMD="docker-compose"
    else
        COMPOSE_CMD="docker compose"
    fi
    
    $COMPOSE_CMD --env-file plane.env -f docker-compose.production.yml ps
}

# HTTP erişimini test et
test_http_access() {
    print_info "HTTP erişimi test ediliyor..."
    
    # Local test
    if curl -s -o /dev/null -w "%{http_code}" http://localhost:8082 | grep -q "200"; then
        print_success "HTTP erişimi başarılı (localhost:8082)"
    else
        print_error "HTTP erişimi başarısız (localhost:8082)"
        return 1
    fi
    
    # External test
    if curl -s -o /dev/null -w "%{http_code}" http://216.9.225.117:8082 | grep -q "200"; then
        print_success "HTTP erişimi başarılı (216.9.225.117:8082)"
    else
        print_warning "HTTP erişimi başarısız (216.9.225.117:8082) - Sunucu dışından erişim gerekli"
    fi
}

# HTTPS erişimini test et
test_https_access() {
    print_info "HTTPS erişimi test ediliyor..."
    
    # Local test
    if curl -s -k -o /dev/null -w "%{http_code}" https://localhost:4430 | grep -q "200"; then
        print_success "HTTPS erişimi başarılı (localhost:4430)"
    else
        print_warning "HTTPS erişimi başarısız (localhost:4430) - SSL sertifikası gerekli olabilir"
    fi
}

# Port kullanımını kontrol et
check_ports() {
    print_info "Port kullanımı kontrol ediliyor..."
    
    # Port 8082 kontrolü
    if lsof -i :8082 >/dev/null 2>&1; then
        print_success "Port 8082 kullanımda"
    else
        print_error "Port 8082 kullanımda değil"
    fi
    
    # Port 4430 kontrolü
    if lsof -i :4430 >/dev/null 2>&1; then
        print_success "Port 4430 kullanımda"
    else
        print_error "Port 4430 kullanımda değil"
    fi
}

# Log kontrolü
check_logs() {
    print_info "Son loglar kontrol ediliyor..."
    
    # Docker Compose komutunu belirle
    if command -v docker-compose &> /dev/null; then
        COMPOSE_CMD="docker-compose"
    else
        COMPOSE_CMD="docker compose"
    fi
    
    echo "=== Plane Proxy Logs ==="
    $COMPOSE_CMD --env-file plane.env -f docker-compose.production.yml logs plane-proxy --tail=5
    
    echo ""
    echo "=== Plane API Logs ==="
    $COMPOSE_CMD --env-file plane.env -f docker-compose.production.yml logs plane-api --tail=5
}

# Ana test fonksiyonu
run_tests() {
    print_info "Plane deployment testleri başlatılıyor..."
    
    # Servis durumu
    check_services
    echo ""
    
    # Port kontrolü
    check_ports
    echo ""
    
    # HTTP testi
    test_http_access
    echo ""
    
    # HTTPS testi
    test_https_access
    echo ""
    
    # Log kontrolü
    check_logs
    echo ""
    
    print_success "Test tamamlandı!"
    print_info "Erişim URL'leri:"
    print_info "  HTTP:  http://216.9.225.117:8082"
    print_info "  HTTPS: https://216.9.225.117:4430"
}

# Ana fonksiyon
main() {
    run_tests
}

# Script'i çalıştır
main "$@"
