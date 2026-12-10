locals {
  nodes_map = { for n in var.nodes : n.name => n }
}

resource "hyperv_vhd" "os" {
  for_each = local.nodes_map

  path   = "${var.vm_storage_dir}\\${var.cluster_name}-${each.key}.vhdx"
  source = var.base_vhdx_path
  size   = each.value.disk_size_gb * 1024 * 1024 * 1024
}

resource "hyperv_machine_instance" "this" {
  for_each = local.nodes_map

  name                   = "${var.cluster_name}-${each.key}"
  generation             = 2
  processor_count        = each.value.cpus
  static_memory          = true
  memory_startup_bytes   = each.value.memory_mb * 1024 * 1024
  automatic_start_action = "StartIfRunning"
  automatic_stop_action  = "ShutDown"
  checkpoint_type        = "Disabled"
  state                  = "Running"

  vm_firmware {
    enable_secure_boot = "Off"
  }

  vm_processor {
    expose_virtualization_extensions = false
  }

  network_adaptors {
    name                = "eth0"
    switch_name         = var.switch_name
    dynamic_mac_address = each.value.mac_address == ""
    static_mac_address  = each.value.mac_address != "" ? each.value.mac_address : null
    vlan_access         = var.vlan_id != null
    vlan_id             = var.vlan_id
    wait_for_ips        = true
  }

  hard_disk_drives {
    controller_type     = "Scsi"
    controller_number   = 0
    controller_location = 0
    path                = hyperv_vhd.os[each.key].path
  }

  dynamic "dvd_drives" {
    for_each = each.value.seed_iso_path != "" ? [each.value.seed_iso_path] : []
    content {
      controller_number   = 0
      controller_location = 1
      path                = dvd_drives.value
    }
  }
}
