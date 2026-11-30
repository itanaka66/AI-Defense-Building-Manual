---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 1"
subtitle: "Part 10: Preparing the AI Defense Manager"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 10 of Volume 1 of the "AI Autonomous Cyber Defense System Build Manual". In Part 9 we restored the Collector and checked the monitoring infrastructure. In Part 10 we move the build on to its next stage: we create a new VM, the "AI Defense Manager" (VM 230), which handles AI analysis and decisions, and do its initial setup and checks.

## Notation

- Commands are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Each step begins with "Run on", which says where to run it.

# Chapter 1: Creating the AI Defense Manager (VM 230)

The part responsible for AI analysis, decisions and responses is built as an independent new VM rather than placed in an existing one.

## 1.1 Checking the Location and Free Space

**Run on: Proxmox host pve (root)**

⟦C0⟧

⟦C1⟧

`local-lvm` (volume group `pve`) is on an NVMe SSD (`/dev/nvme0n1p3`). At build time the thin pool was about 794 GiB, 60.86% used.

⟦C2⟧

Confirm that VMID 230 is not in use (that no configuration exists for it).

⟦C3⟧

⟦C4⟧

At build time `ubuntu-24.04.5-live-server-amd64.iso` was present, and about 124 GiB of the host's roughly 283 GiB of memory was free.

## 1.2 Creating and Starting the VM

| Item | Setting |
|---|---|
| VMID / name | 230 / `ai-defense-manager` |
| CPU / memory | 4 cores (`host`) / 8 GB |
| Disk | 100 GB on `local-lvm` (`discard=on`, `iothread=1`) |
| Network | `vmbr0` (virtio) |
| QEMU Guest Agent | Enabled |

**Run on: Proxmox host pve (root)**

⟦C5⟧

A warning says that protection against the thin pool running out of space is disabled, but the VM is created.

⟦C6⟧

⟦C7⟧

⟦C8⟧

⟦C9⟧

## 1.3 Installing Ubuntu Server

Open the "Console" of VM 230 in the Proxmox web UI, choose `Try or Install Ubuntu Server`, and install with the following settings.

| Item | Setting |
|---|---|
| Language | English |
| Keyboard | Japanese |
| Network | DHCP |
| Proxy | Blank |
| Mirror | Default |
| Storage | Use an entire disk (target only the 100 GB virtual disk), LVM enabled |
| User name | `aidefense` |
| Host name | `ai-defense-manager` |
| OpenSSH Server | Install |
| Featured snaps | Select none |

On the storage screen, take care not to select anything other than the 100 GB virtual disk (such as host disks or RAID_A/RAID_B).

# Chapter 2: Network and Reachability of Neighboring Servers

## 2.1 Addresses and Routes

**Run on: VM 230 ai-defense-manager (root)**

⟦C10⟧

⟦C11⟧

At build time, DHCP assigned `192.168.0.33/24`, and the default gateway was `192.168.0.1`.

## 2.2 Reachability of security-core and Ollama

**Run on: VM 230 ai-defense-manager (root)**

⟦C12⟧

⟦C13⟧

Connect to the API of the existing Ollama (GPU server, `192.168.0.180`) and get the list of available models.

⟦C14⟧

# Chapter 3: OS Updates and Initial Checks

## 3.1 Updating Packages

**Run on: VM 230 ai-defense-manager (root)**

⟦C15⟧

⟦C16⟧

First check what would change with a trial run (simulation) only.

⟦C17⟧

At build time there were 29 upgrades, 0 new installs and 0 removals, with 11 systemd-related packages held back (not included).

⟦C18⟧

⟦C19⟧

At build time it showed `REBOOT_NOT_REQUIRED`, so no reboot was needed.

## 3.2 SSH State

**Run on: VM 230 ai-defense-manager (root)**

⟦C20⟧

⟦C21⟧

⟦C22⟧

⟦C23⟧

⟦C24⟧

At build time, a Windows PC (`192.168.0.251`) was connected over SSH as `aidefense` with password authentication, and no public keys were registered for either root or `aidefense`. To keep the current connection, the SSH settings, such as switching to public-key authentication, were not changed.

## 3.3 Checking Resources

**Run on: VM 230 ai-defense-manager (root)**

⟦C25⟧

⟦C26⟧

⟦C27⟧

⟦C28⟧

⟦C29⟧

At build time the root allocation was 48 GB, and space remained in the volume group `ubuntu-vg` (about 98 GB) (this is the installer's default behavior). Memory was 7.8 GiB and the CPU was four AMD EPYC cores.

## 3.4 Network, Time and Host Name

**Run on: VM 230 ai-defense-manager (root)**

⟦C30⟧

⟦C31⟧

At build time the setting was simple DHCP (no change needed).

⟦C32⟧

⟦C33⟧

## 3.5 Reachability of the Wazuh API and the Ollama API

**Run on: VM 230 ai-defense-manager (root)**

⟦C34⟧

⟦C35⟧

If both show `succeeded`, they are reachable.

## 3.6 Python

**Run on: VM 230 ai-defense-manager (root)**

⟦C36⟧

⟦C37⟧

At build time this was Python 3.12.3.

# Summary of Part 10

## What Was Done

| Order | Details |
|---|---|
| 1 | Checked the location and free space for the AI Defense Manager (VM 230) |
| 2 | Created VM 230 (`192.168.0.33`) and installed Ubuntu Server 24.04.5 |
| 3 | Checked the network and reachability of neighboring servers (security-core and Ollama) |
| 4 | Updated the OS and checked SSH, resources, time, reachability of the Wazuh and Ollama APIs, and Python |

## Remaining Issues

- **[Risk, open]** SSH on VM 230 still uses password authentication. It has not been switched to public-key authentication.
