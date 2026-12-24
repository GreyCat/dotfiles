#!/bin/sh -ef

. /etc/os-release

# Install modern fish

if [ "$ID" = ubuntu ]; then
    # https://launchpad.net/~fish-shell/+archive/ubuntu/release-3
    sudo apt-add-repository --yes ppa:fish-shell/release-3
    sudo apt-get update
    sudo apt-get install -y fish

    sudo chsh -s /usr/bin/fish "$USER"
elif [ "$ID" = azurelinux ] && [ "${VERSION_ID%%.*}" = 4 ]; then
    sudo tee /etc/yum.repos.d/azurelinux-builddeps.repo >/dev/null <<'EOF'
[azurelinux-builddeps]
name=Azure Linux 4 build dependencies
baseurl=https://packages.microsoft.com/azurelinux/4/prod/builddeps/$basearch
enabled=1
gpgcheck=1
gpgkey=file:///etc/pki/rpm-gpg/RPM-GPG-KEY-azurelinux-$releasever-$basearch
includepkgs=fish
EOF
    sudo dnf install -y fish

    sudo chsh -s /usr/bin/fish "$USER"
fi
