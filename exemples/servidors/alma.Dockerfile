# Servidor de pràctiques: AlmaLinux 10 amb systemd i SSH, com una màquina petita.
FROM almalinux:10
RUN dnf -y -q install systemd openssh-server sudo python3 python3-libdnf5 iproute procps-ng cronie firewalld \
      || dnf -y -q install systemd openssh-server sudo python3 python3-dnf iproute procps-ng cronie firewalld ; \
    dnf clean all && rm -f /etc/ssh/ssh_host_* /run/nologin \
    && useradd -m -s /bin/bash ansible && printf 'ansible ALL=(ALL) NOPASSWD: ALL\n' >/etc/sudoers.d/ansible && chmod 440 /etc/sudoers.d/ansible \
    && systemctl mask systemd-udevd.service getty.target console-getty.service && systemctl enable sshd && systemctl disable firewalld
STOPSIGNAL SIGRTMIN+3
CMD ["/sbin/init"]
