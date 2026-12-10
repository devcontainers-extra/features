#!/bin/bash

# TEMPORARILY DISABLED: the scenario below was removed from scenarios.json.
# The python feature makes /usr/local/python group-writable; with installTools=true it already
# created a pipx venv, and pipx (>= 1.20) refuses to reuse it ("cannot trust the Python interpreter
# at /usr/local/python"), so the pipx-package install fails. Re-add once fixed upstream in
# devcontainers/features python (or pipx-package uses the existing pipx with --python <interpreter>).
#
# {
#     "install_black_custom_interpreter": {
#         "image": "debian:bookworm",
#         "features": {
#             "ghcr.io/devcontainers/features/python:1": {
#                 "version": "3.12.12"
#             },
#             "pipx-package": {
#                 "interpreter": "/usr/local/python/3.12.12/bin/python3",
#                 "version": "latest",
#                 "package": "black",
#                 "injections": "tqdm pylint"
#             }
#         }
#     }
# }

set -e

source dev-container-features-test-lib
ls /usr/local/python -l
check "pipx list --short | grep black" pipx list --short | grep "black"
check "black venv uses the custom 3.12.12 interpreter" bash -c "pipx list | grep -A1 'package black' | grep -q 'Python 3.12.12'"


reportResults
