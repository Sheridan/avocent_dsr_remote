# Avocent DSR Remote Launcher

## Description

Old Avocent DSR IP KVM models are outdated, and modern Java versions do not work with the signature types of their JAR files. Additionally, the JNLP applications used for remote host management require older Java. This project is a simple launcher for these JNLP files inside a Docker container with an older Java version.

![Screenshot](media/screenshot.png)

## Prerequisites

- Docker installed and running on the host machine.

## Obtaining the Host Index

To control a specific host, you need its index:

1. Open the Avocent DSR web interface in your browser.
2. Navigate to **Unit View** > **Target Devices**.
3. Hover your mouse over the link for the target device.
4. Look at the bottom of the browser window (status bar) for the link URL, which will end with something like `...&index=X`. Note the value of `X`.

## Usage

Run the launcher script with the following options:

```bash
./run.sh -h <kvm_address> -i <index> -u <username> -p <password>
```

- `-h <kvm_address>`: IP address or hostname of the Avocent DSR KVM.
- `-i <index>`: The host index obtained from the web interface.
- `-u <username>`: Username for authentication.
- `-p <password>`: Password for authentication.

Example:
```bash
./run.sh -h kvm-dsr2030.mydomain.local -i 3 -u Admin -p admin
```

This command will:
- Start a Docker container with the appropriate Java environment.
- Launch the JNLP application for remote control of the specified host.

## Cleanup

To clean up Docker containers, images, and local storage created by this project, run:

```bash
./cleanup.sh
```

This script will:
- Remove any containers named `avocent-jnlp-*`.
- Delete images built for this project (`avocent-jnlp-*`).
- Remove the `.storage` directory containing downloaded JNLP files.
- Prune unused Docker images.

## Additional Notes

- Ensure the `files/deployment.properties` is configured if needed (refer to the file for details).
- The `entrypoint.sh` handles the launching logic inside the container.

## Motivation

I bought a used Avocent DSR2030 device and, although I updated it to the latest firmware, I still couldn't access remote management of the connected hosts using standard methods. Moreover, the standard DSView software is also unavailable, and support for my device has been removed in new versions. I had to write this.
