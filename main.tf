terraform { # La balise terraform contient toutes les configurations et #les providers utilisé pour orchestrer notre infrastructure
  # Un provider c'est un plugin que terraform pour créer et gérer les #resources
  required_providers {
    google = {                     # Ici nous avons la balise du provider
      source  = "hashicorp/google" # La clé source contient le lien où #terraform ira télécharger le provider
      version = "6.8.0"            # Nous permet de définir la version du provider
    }
  }
}

provider "google" {                    # Ce block nous permet de paramêtrer le provider #sélectionné
  project = "logical-zephyr-475315-g7" #L'identifiant du projet dans GCP
  region  = "us-central1"              #La region où les resources seront déployé
  zone    = "us-central1-c"            #La zone dans la quelle les resources seront #déployé
}

resource "google_compute_network" "vpc_network_new" { #Le block resource #nous permet de définir les resource qu'on souhaite déployé
  #La première chaine c'est le type de la resource
  #La deuxième chaine c'est le nom de la resource
  name = "lab-terraform-network"
}

resource "google_compute_instance" "vm_instance1" {
  name         = "terraform-instance-load-balancer" # Le nom de la #machine virtuelle
  machine_type = "e2-micro"                         #A travers cette commande on défini la ram #et la CPU de notre VM

  boot_disk { # Block pour définir l'OS et le disc qu'on souhaite utilisé
    initialize_params {
      image = "debian-cloud/debian-12"
      type  = "pd-standard"
    }
  }

  network_interface { # Avec ce block on spécifie le réseau dans le quel #on créera notre VM
    network = google_compute_network.vpc_network_new.name
    access_config {
    }
  }
}
resource "google_compute_instance" "vm_instance2" {
  name         = "terraform-instance-app1"
  machine_type = "e2-micro"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      type  = "pd-standard"
    }
  }

  network_interface {
    network = google_compute_network.vpc_network_new.name
    access_config {
    }
  }
}
resource "google_compute_instance" "vm_instance3" {
  name         = "terraform-instance-app2"
  machine_type = "e2-micro"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      type  = "pd-standard"
    }
  }

  network_interface {
    network = google_compute_network.vpc_network_new.name
    access_config {
    }
  }
}

resource "google_compute_firewall" "vpc_network_new" { # Avec ce block on définit les régle du pare feu de notre réseau
  name    = "rules-firewall-lab"
  network = google_compute_network.vpc_network_new.name

  allow {
    protocol = "icmp"
  }

  allow {
    protocol = "tcp"
    ports    = ["80", "8080", "1000-2000", "22"]
  }
  source_ranges = ["0.0.0.0/0"] # N'importe quelle adresses peux entrer #dans le réseau à l'aide des ports et du protocol scpécifié plus haut
}