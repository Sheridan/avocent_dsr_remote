#!/usr/bin/env bash
set -e

echo "============[DEBUG] Startup Diagnostics ============"
date
echo "User: $(whoami)"
echo "Java home: $JAVA_HOME"
echo "Display: $DISPLAY"
java -version
# javaws -version
echo "----------------------------------------------------"

if [ ! -f "$1" ]
then
  echo "[ERROR] JNLP file not found: $1"
  echo "Contents of /opt/app:"
  ls -l /opt/app || true
  exit 2
fi

# cat /etc/.java/deployment/deployment.config
# cat ${JAVA_HOME}/lib/deployment.config

xset q >/dev/null 2>&1 || echo "[WARN] X11 may not be available"

echo "----------------------------------------------------"
echo "[INFO] Launching Java Web Start..."
echo "----------------------------------------------------"

# ls -la .java
# ls -la /opt/java/jdk1.6.0_45/jre/bin/java

exec javaws -verbose -wait "$1"
