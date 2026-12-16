# petclinic-ops

- **Nazwa joba Jenkinsa:** `Petclinic-Docke`
- **Gałąź:** `docker`
- **Adres aplikacji (bezpośrednio):** http://localhost:8090/ (healthcheck: http://localhost:8090/actuator/health)
- **Droga żądania (reverse proxy):** przeglądarka → port 8091 (http://localhost:8091/) → Nginx (`burger-proxy`) → `burger-petclinic:8080`
