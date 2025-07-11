# Azure Network Balancer Terraform Module

[![Changelog](https://img.shields.io/badge/changelog-release-green.svg)](CHANGELOG.md)
[![Notice](https://img.shields.io/badge/notice-copyright-blue.svg)](NOTICE)
[![Apache V2 License](https://img.shields.io/badge/license-Apache%20V2-orange.svg)](LICENSE)
[![OpenTofu Registry](https://img.shields.io/badge/opentofu-registry-yellow.svg)](https://search.opentofu.org/module/CloudAstro/network-loadbalancer/azurerm/)

This module is designed to create and manage Azure Load Balancers (NLBs), which distribute incoming network traffic across multiple virtual machines (VMs) to ensure high availability and reliability. The module supports configuring frontend IP configurations, backend address pools, load balancing rules, and probes.

## Features
- **Load Balancer Management**: Creates and manages Azure Load Balancers within a specified resource group.
- **Frontend IP Configuration**: Supports both public and private frontend IP configurations for the load balancer.
- **Backend Address Pools**: Defines pools of virtual machines that will receive traffic from the load balancer.
- **Load Balancing Rules**: Configures rules for distributing traffic across backend VMs, including protocol, port, and session persistence settings.
- **Health Probes**: Enables the creation of custom health probes to monitor the status of backend VMs and ensure only healthy instances receive traffic.
- **Outbound Rules**: Configures outbound rules to define how traffic leaving the Azure network is handled.

## Example Usage
 There are two example that demonstrates how to create a Public and Internal NetowrkLoad Balancer with a backend address pool, a load balancing rule, and a health probe.
