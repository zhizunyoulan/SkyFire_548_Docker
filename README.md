# SkyFire Deployment Guide

## Version Information
- **SkyFire Repository Version Date**: January 23, 2026
- **Database Version**: 24.001 (Released on August 7, 2025)

## Deployment Overview

SkyFire uses Docker containerization for deployment, managing multiple service containers (database, authentication server, and world server) through Docker Compose. The deployment process consists of two main steps: building Docker images and running containers.

## 1. Preparation

### 1.1 Environment Requirements
- Docker and Docker Compose installed
- Sufficient disk space for building images and storing data

### 1.2 Obtain SkyFire Source Code
Download the latest source code from the [SkyFire official website](https://github.com/ProjectSkyfire/SkyFire_548).

## 2. Build Docker Images

### 2.1 Prepare Build Environment
1. Copy the contents of the `build` directory to the root directory of the SkyFire source code
2. Edit the `.env` file and modify the following configuration:
   - `DOCKER_IMAGE_TAG`: Set the version number for the Docker images to be built

### 2.2 Build Images
Execute the following command in the source code root directory:
```bash
docker compose build
```

This command will build the `worldserver` and `authserver` images.

### 2.3 Extract Client Data (Optional)
If you need to extract data from the client:
1. Run the `sf-builder` container, binding your host's WoW directory:
   ```bash
   docker run -v /path/to/your/wow/directory:/wow sf-builder
   ```
2. Use the pre-compiled extraction tools inside the container, located at:
   ```
   /usr/local/bin
   ```

## 3. Prepare Database

1. Edit the `run/.env` file to configure database connection information
2. Execute the following command in the `run` directory:
   ```bash
   docker compose up -d sf-database
   ```
3. Initialize the database using SQL files downloaded from the official source


## 4. Deploy and Run

Execute the following command in the `run` directory:
```bash
docker compose up -d
```

This command will create and run the `worldserver` and `authserver` containers.

## 5. Client Patching

Use the pre-compiled exe files in the `tools` directory to patch `wow.exe`.

## 6. Reference Documentation

- [SkyFire Official Documentation](https://github.com/ProjectSkyfire/SkyFire_548)
- `Installation.md` file in the root directory (SkyFire official documentation)

## 7. Known Issues

- Hunter's Call Pet ability doesn't work when the icon is placed on the action bar; it only works when clicked from the spell book
- When a hunter dismisses their pet and tames a new one, the old pet disappears and cannot be summoned again

## 8. Notes

- The build process may take a long time, depending on system performance
- Database initialization will take some time during the first run
- Regularly back up the database to prevent data loss
- Follow official update guidelines to keep images and database updated
- If running on Linux, ensure the `etc` and `logs` directories (already present in the `run` directory) have ownership set to user ID 1000. Otherwise, Docker will create these directories with root ownership, and the container (running as user ID 1000) will be unable to read configuration files or write logs, causing startup failure.

---

This completes the SkyFire deployment guide. We hope it helps you successfully deploy your server!