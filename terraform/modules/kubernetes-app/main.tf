resource "kubernetes_config_map_v1" "fluentbit" {
  count = var.enable_fluentbit_sidecar ? 1 : 0

  metadata {
    name = "${var.app_name}-fluentbit-config"
  }

  data = {
    "fluent-bit.conf" = <<-EOF
      [SERVICE]
          Flush        5
          Log_Level    info
          Daemon       off

      [INPUT]
          Name         tail
          Path         /var/log/*.log
          Tag          app.*

      [OUTPUT]
          Name         stdout
          Match        *
    EOF
  }
}

resource "kubernetes_deployment_v1" "app" {
  metadata {
    name = var.app_name
    labels = {
      app = var.app_name
    }
  }

  spec {
    replicas = var.replicas

    selector {
      match_labels = {
        app = var.app_name
      }
    }

    template {
      metadata {
        labels = {
          app = var.app_name
        }
      }

      spec {
        container {
          name  = var.app_name
          image = var.app_image

          port {
            container_port = var.app_port
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "128Mi"
            }
            limits = {
              cpu    = "250m"
              memory = "256Mi"
            }
          }

          liveness_probe {
            http_get {
              path = "/"
              port = var.app_port
            }
            initial_delay_seconds = 5
            period_seconds        = 10
          }

          readiness_probe {
            http_get {
              path = "/"
              port = var.app_port
            }
            initial_delay_seconds = 3
            period_seconds        = 5
          }
        }

        dynamic "container" {
          for_each = var.enable_fluentbit_sidecar ? [1] : []
          content {
            name  = "fluentbit"
            image = "fluent/fluent-bit:3.2"

            resources {
              requests = {
                cpu    = "50m"
                memory = "64Mi"
              }
              limits = {
                cpu    = "100m"
                memory = "128Mi"
              }
            }

            volume_mount {
              name       = "fluentbit-config"
              mount_path = "/fluent-bit/etc/"
            }
          }
        }

        dynamic "volume" {
          for_each = var.enable_fluentbit_sidecar ? [1] : []
          content {
            name = "fluentbit-config"
            config_map {
              name = kubernetes_config_map_v1.fluentbit[0].metadata[0].name
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "app" {
  metadata {
    name = var.app_name
    labels = {
      app = var.app_name
    }
  }

  spec {
    selector = {
      app = var.app_name
    }

    port {
      protocol    = "TCP"
      port        = 80
      target_port = var.app_port
    }

    type = "ClusterIP"
  }
}
