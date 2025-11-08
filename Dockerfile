# Используем 32-битную Ubuntu для совместимости со старым JDK
FROM i386/ubuntu:16.04

ARG USER_ID=1000
ARG GROUP_ID=1000

LABEL maintainer="Sheridan" \
      description="Legacy Java 6u45 JNLP runner for Avocent/KVM"

RUN apt-get update && apt-get install -y \
    wget ca-certificates file vim net-tools iputils-ping \
    libxext6 libxrender1 libxtst6 libxi6 libnss3 xauth x11-apps \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/java

RUN wget -nv https://planetone.online/downloads/java/jdk-6u45-linux-i586.bin -O jdk.bin && \
    chmod +x jdk.bin && \
    ./jdk.bin -noregister && \
    ln -s /opt/java/jdk1.6.0_45 /opt/java/jre && \
    rm jdk.bin

RUN chown -R root:root /opt/java && chmod -R 755 /opt/java

ENV JAVA_HOME=/opt/java/jre
ENV PATH=$JAVA_HOME/bin:$PATH

RUN mkdir -p /etc/.java/deployment
COPY files/deployment.properties /etc/.java/deployment/deployment.config
COPY files/deployment.properties /opt/java/jre/lib/deployment.config

RUN ls -l $JAVA_HOME/bin/java* && \
    $JAVA_HOME/bin/java -version || true && \
    ls -l $JAVA_HOME/bin/javaws || true

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

RUN groupadd -g ${GROUP_ID} worker && \
    useradd -m -u ${USER_ID} -g ${GROUP_ID} -s /bin/bash worker
ENV HOME=/home/worker
WORKDIR /home/worker

USER worker

RUN mkdir -p /home/worker/.java

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
# CMD []
