#!/bin/bash
# Copyright 2026 OpenVPN Inc <sales@openvpn.net>
# SPDX-License-Identifier: Apache-2.0

set -ex

if [ ! -c /dev/net/tun ]; then
    mkdir -p /dev/net
    mknod /dev/net/tun c 10 200
fi

# clear old sock and pid files
rm -rf /ovpn/sock/*
rm -rf /ovpn/tmp/*.pid

if [ ! -f /openvpn/etc/docker-init ]; then
    rm -rf /openvpn/etc
    cp -a /usr/local/openvpn_as/etc.docker.bak /openvpn/etc
    # AS Zero-connection subscription key for Docker deployments.
    #
    # This key does not grant any VPN connections. It is applied once, on the
    # first container start, so that on first login the Admin UI asks you to
    # activate Access Server. Sign up at https://myaccount.openvpn.com to get a
    # free subscription key for 2 connections (or buy one for more).
    # If you already have a subscription key, activate it in the Admin UI or with:
    #     docker exec <container> sacli --value "<your key>" LoadSubscription
    #
    # This applies to new installations only, i.e. when /openvpn holds no
    # existing configuration. Upgrading the image or recreating the container
    # with an existing /openvpn volume skips this step and keeps your current
    # configuration and subscription/license untouched.
    LICENSE="ewogICJub25jZSI6ICI2QTkxQzlGMkZGRTY0QTc2QzZGOUI0QzVBRkVGRTdCQTBGMTc2MjYzNTM2M0U0RDM1QjZFOENCMEY0OEI5NDMzIiwKICAic3Via2V5IjogIkRPTk9UUkVNT1ZFcE9UZEdNRmRLR09pX0RPQ0tFUlpFUk9DT05OUnRIXzI4YjA1YmYzYWUwNjI1MjNlYzY3MTUzNzBhMzY5OTYzNTEyYmVjMTIiLAogICJpYXQiOiAxNzkyMDY3OTk3Cn0="
    /usr/local/openvpn_as/bin/ovpn-init --force --batch --no_start --license "$LICENSE"
    touch /openvpn/etc/docker-init
else
    cp -a /usr/local/openvpn_as/etc.docker.bak/VERSION /openvpn/etc/VERSION
fi

exec "$@"
