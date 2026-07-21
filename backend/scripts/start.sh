#!/bin/bash
set -euo pipefail
systemctl enable contacts-api
systemctl start contacts-api
