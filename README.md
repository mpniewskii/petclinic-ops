# petclinic-ops

- **Nazwa joba Jenkinsa:** `Petclinic-Docke`
- **Gałąź:** `docker`
- **Adres aplikacji (bezpośrednio):** http://localhost:8090/ (healthcheck: http://localhost:8090/actuator/health)
- **Droga żądania (reverse proxy):** przeglądarka → port 8091 (http://localhost:8091/) → Nginx (`burger-proxy`) → `burger-petclinic:8080`

## Diagnoza awarii 502 (Zadanie 9)

- **Objaw:** HTTP 502 Bad Gateway pod http://localhost:8091/ (etap `Entry Point` kończy się błędem), podczas gdy http://localhost:8090/ i etap `Connection` działają poprawnie.
- **Błędna warstwa:** reverse proxy (Nginx / `burger-proxy`, plik `nginx/default.conf`).
- **Dowód w logu:** `connect() failed (111: Connection refused) while connecting to upstream ... upstream: "http://172.21.0.2:8081/"` w `docker logs burger-proxy`.
- **Poprawka:** zmiana `proxy_pass` w `nginx/default.conf` z powrotem na `http://burger-petclinic:8080`.
