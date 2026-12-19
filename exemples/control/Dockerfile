# Node de control: Ubuntu 26.04 LTS amb ansible-core 2.22 en un entorn propi, sense tocar el Python del sistema.
FROM ubuntu:26.04
ARG UID=1000
RUN apt-get update -q && DEBIAN_FRONTEND=noninteractive apt-get install -y -q --no-install-recommends \
      python3 python3-venv openssh-client git less nano ca-certificates openssl procps \
    && rm -rf /var/lib/apt/lists/* \
    && (userdel -r ubuntu 2>/dev/null || true) && useradd -m -o -u "$UID" -s /bin/bash alumne
COPY requirements.txt requirements.yml /opt/
# Cada paquet de Python ha de coincidir amb l'empremta escrita a requirements.txt.
RUN python3 -m venv /opt/ansible && /opt/ansible/bin/pip install -q --no-cache-dir --require-hashes -r /opt/requirements.txt \
    && /opt/ansible/bin/ansible-galaxy collection install -r /opt/requirements.yml -p /opt/colleccions
ENV PATH=/opt/ansible/bin:/usr/local/bin:/usr/bin:/bin ANSIBLE_CONFIG=/curs/ansible.cfg LC_ALL=C.UTF-8 PYTHONWARNINGS=ignore::UserWarning
RUN install -d -o alumne -g alumne -m 700 /home/alumne/.claus
USER alumne
WORKDIR /curs
