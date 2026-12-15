#!/usr/bin/env bash

set -e

BASE_URL="https://github.com/mitos-editor/mitos"

pkg_dir=~/pkgs
bin_dir=~/.local/bin
cfg_dir=~/.configi/mitos

# Ensure that needed dirs exist
mkdir -p ${pkg_dir}
mkdir -p ${bin_dir}

get_latest_ver() {
    curl -Ls -w %{url_effective} $BASE_URL/releases/latest | tail -n1 | sed 's|^.*/||'
}

download_mitos() {
    [ -d "$pkg_dir/$dst_dir" ] && return

    if [ ! -f $pkg_dir/${pkg} ]; then
      if wget -S --spider "$URL" 2>&1 | grep -q 'HTTP/1.1 200 OK' ; then
        echo "Downloading mitos pkg from github ($BASE_URL)"
        wget -q -P $pkg_dir $URL || die "Downloading pkg from gitlab had failed"
      else
        echo "Invalid URL: $URL"
        exit 1
      fi
    fi
}

setup_mitos() {
    echo "Setting up mitos"
    set -x
    cd ${pkg_dir}
    find ./ -type d -name 'mitos-*' | head -n+2 | xargs rm -rf

    [ -d "${dst_dir}" ] || tar xf ${dst_dir}.tar.xz
    ls -rt mitos-*.tar.xz | tail -n+3 | xargs rm -rf

    rm -rf mitos; ln -s ${dst_dir} mitos
    rm -rf ${bin_dir}/ms; ln -s ${pkg_dir}/mitos/ms ${bin_dir}/ms
}

config_mitos() {
  if [ -f "${cfg_dir}/config.toml" ]; then
    cd ${cfg_dir}/
    git pull --rebase origin main
  else
    git clone git@prem.github.com:hprem/mitos_cfg.git ${cfg_dir}/
  fi
}

version=$1
[ -n "$version" ] || version=$(get_latest_ver)
dst_dir="mitos-${version}-x86_64-linux"
pkg="${dst_dir}.tar.xz"
URL="${BASE_URL}/releases/download/${version}/${pkg}"

echo "Installing mitos (version: $version)"
echo " -- pkg_dir: $pkg_dir, pkg: $pkg"
download_mitos
setup_mitos
config_mitos
