# Servidor de pràctiques: Ubuntu 26.04 LTS amb systemd i SSH, com una màquina petita.
FROM ubuntu:26.04
RUN apt-get update -q && DEBIAN_FRONTEND=noninteractive apt-get install -y -q --no-install-recommends \
      systemd systemd-sysv dbus openssh-server sudo python3 python3-apt ca-certificates cron iproute2 procps nftables \
    && rm -rf /var/lib/apt/lists/* /etc/ssh/ssh_host_* \
    && useradd -m -s /bin/bash ansible && printf 'ansible ALL=(ALL) NOPASSWD: ALL\n' >/etc/sudoers.d/ansible && chmod 440 /etc/sudoers.d/ansible \
    && systemctl mask systemd-resolved.service systemd-udevd.service getty.target console-getty.service && systemctl enable ssh
STOPSIGNAL SIGRTMIN+3
CMD ["/sbin/init"]
