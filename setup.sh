#!/bin/bash
set -e

mkdir -p certs

# Generate CA certificate and private key (ECDSA for Firefox compatibility)
openssl ecparam -genkey -name prime256v1 -out certs/ca.key
openssl req -new -x509 -key certs/ca.key -out certs/ca.pem -days 3650 -subj "/CN=CA"

# Generate server key and CSR (ECDSA for Firefox compatibility)
openssl ecparam -genkey -name prime256v1 -out certs/server.key
openssl req -new -key certs/server.key -out certs/server.pem -subj "/CN=localhost"

# Sign server certificate with CA (include SAN for localhost)
openssl x509 -req -days 365 -in certs/server.pem -CA certs/ca.pem -CAkey certs/ca.key -set_serial 02 -out certs/server.crt \
  -extfile <(printf "subjectAltName=DNS:localhost,DNS:app,IP:127.0.0.1")

# Generate client key and CSR (used by Caddy to connect to backend)
openssl ecparam -genkey -name prime256v1 -out certs/client.key
openssl req -new -key certs/client.key -out certs/client.pem -subj "/CN=client"

# Sign client certificate with CA
openssl x509 -req -days 365 -in certs/client.pem -CA certs/ca.pem -CAkey certs/ca.key -set_serial 01 -out certs/client.crt

# Generate user key and CSR (for browser import, ECDSA for Firefox compatibility)
openssl ecparam -genkey -name prime256v1 -out certs/user.key
openssl req -new -key certs/user.key -out certs/user.pem -subj "/CN=user"

# Sign user certificate with CA
openssl x509 -req -days 365 -in certs/user.pem -CA certs/ca.pem -CAkey certs/ca.key -set_serial 03 -out certs/user.crt

# Convert user cert to PKCS12 format (for browser import)
openssl pkcs12 -export -legacy -out certs/user.pfx -inkey certs/user.key -in certs/user.crt -certfile certs/ca.pem -passout pass:123456
