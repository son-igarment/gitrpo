#!/usr/bin/env bash
#
# AOSP / Git-Repo bootstrap for WSL2 Ubuntu.
# Run INSIDE the WSL Ubuntu shell:  bash wsl-aosp-setup.sh
#
# It installs the `repo` tool, sets git identity, and runs `repo init`.
# It does NOT run `repo sync` (the 800GB+ fetch) — that command is printed
# at the end for you to launch when you're ready.

set -euo pipefail

# ---- Config (edit if needed) ------------------------------------------------
GIT_USER_NAME="sonpham-senior-embedded-AI"
GIT_USER_EMAIL="son.pham@nauto.com"
MANIFEST_URL="ssh://admin@10.221.11.119:29418/platform/manifest"
MANIFEST_FILE="qcm6490-T-all_20230319_dev.xml"
MANIFEST_BRANCH="nauto"
WORKDIR="${HOME}/AOSP_code"
# -----------------------------------------------------------------------------

echo "==> Installing prerequisites (git, curl, python3) ..."
sudo apt-get update -y
sudo apt-get install -y git curl python3 python-is-python3

echo "==> Installing the repo launcher into ~/.bin ..."
mkdir -p "${HOME}/.bin"
curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo > "${HOME}/.bin/repo"
chmod a+rx "${HOME}/.bin/repo"

echo "==> Ensuring ~/.bin is on PATH (in ~/.bashrc) ..."
if ! grep -qs 'HOME/.bin' "${HOME}/.bashrc"; then
  echo 'export PATH="${HOME}/.bin:${PATH}"' >> "${HOME}/.bashrc"
fi
export PATH="${HOME}/.bin:${PATH}"

echo "==> Setting git identity ..."
git config --global user.name  "${GIT_USER_NAME}"
git config --global user.email "${GIT_USER_EMAIL}"

echo "==> Creating workspace ${WORKDIR} and running repo init ..."
mkdir -p "${WORKDIR}"
cd "${WORKDIR}"
repo init -u "${MANIFEST_URL}" -m "${MANIFEST_FILE}" -b "${MANIFEST_BRANCH}"

echo
echo "============================================================"
echo " repo init complete. To start the (multi-hour) sync, run:"
echo
echo "   cd ${WORKDIR}"
echo "   nohup repo sync -c -j4 > sync.log 2>&1 &"
echo
echo " Monitor with:   tail -f ${WORKDIR}/sync.log"
echo " Check process:  ps aux | grep '[r]epo'"
echo " Check growth:   df -h ."
echo "============================================================"
