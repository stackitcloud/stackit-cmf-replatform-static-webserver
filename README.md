# STACKIT CMF Static Webserver Example

Dieses Repository stellt eine provider-native Terraform-Referenz fuer statische Auslieferung auf STACKIT bereit.

Der Stack umfasst:

- Object Storage Bucket als Origin fuer statische Inhalte
- CDN Distribution mit Bucket-Backend
- Load Balancer mit Zielserver
- Observability plus LB-Credentials-Referenz fuer Logs und Metriken

## Usage

1. `cp env.tfvars.example terraform.tfvars`
2. Werte in `terraform.tfvars` anpassen
3. `terraform init`
4. `terraform plan`
5. `terraform apply`

## Prerequisites

- Terraform >= 1.5
- STACKIT Provider-Authentifizierung (Service Account oder Umgebungsvariablen)
- Gueltige `server_image_id` im Zielprojekt
- `enable_beta_resources = true` fuer CDN

## Architecture Notes

- Object Storage Credentials Group und Bucket werden in der empfohlenen Reihenfolge erzeugt.
- CDN nutzt den Bucket als Backend (`type = "bucket"`) und verwendet dedizierte Access Keys.
- Fuer den Load Balancer wird eine minimale Zielinfrastruktur erstellt:
  - Netzwerk
  - Netzwerkschnittstelle
  - Zielserver
  - Public IP
- Observability wird ueber
  - `stackit_observability_credential`
  - `stackit_loadbalancer_observability_credential`
    in den Load Balancer eingebunden.

## Features

- `setup_observability`: Observability + LB Observability Credential aktivieren
- `setup_workload`: Object Storage, CDN, Netzwerk, Zielserver und Load Balancer aktivieren

## Key Outputs

- `bucket_name`
- `cdn_distribution_id`
- `cdn_managed_domain`
- `loadbalancer_external_ip`
- `observability_instance_id`
- `purpose_message`

## Cleanup

- `terraform destroy`
