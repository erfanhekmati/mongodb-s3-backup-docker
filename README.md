# MongoDB S3 Backup (Liara / AWS / MinIO Compatible)

A lightweight Docker image that automatically backs up a MongoDB database to any **S3-compatible storage** (AWS S3, Liara Space, MinIO, etc.).

---

## 🧩 Features

✅ Automated backups every 6 hours via cron  
✅ Works with any S3-compatible endpoint  
✅ Simple configuration through environment variables  
✅ Includes `mongodump` from official MongoDB tools  

---

## 🐳 Usage

### 1. Run via Docker Compose

```yaml
services:
  mongodb-backup:
    image: erfanhekmati/mongodb-s3-backup:latest
    container_name: mongodb-backup
    restart: unless-stopped
    environment:
      - MONGODB_URI=mongodb://user:pass@mongodb-primary:27017/mydb?replicaSet=rs0
      - AWS_ACCESS_KEY_ID=your-access-key
      - AWS_SECRET_ACCESS_KEY=your-secret-key
      - AWS_DEFAULT_REGION=default
      - AWS_ENDPOINT_URL=https://storage.c2.liara.space
      - S3_BUCKET=ako-backup
    volumes:
      - ./backups:/backups
```

---

### 2. Run directly with Docker

```bash
docker run -d \
  --name mongodb-backup \
  -e MONGODB_URI="mongodb://user:pass@host:27017/db" \
  -e AWS_ACCESS_KEY_ID="your-access-key" \
  -e AWS_SECRET_ACCESS_KEY="your-secret-key" \
  -e AWS_ENDPOINT_URL="https://storage.c2.liara.space" \
  -e S3_BUCKET="ako-backup" \
  -v $(pwd)/backups:/backups \
  erfanhekmati/mongodb-s3-backup:latest
```

---

## ⚙️ Environment Variables

| Variable | Description | Example |
|-----------|-------------|----------|
| `MONGODB_URI` | Connection string to your MongoDB | `mongodb://user:pass@mongodb:27017/db` |
| `AWS_ACCESS_KEY_ID` | S3 Access Key | `9d1lk62rqqfrbl1f` |
| `AWS_SECRET_ACCESS_KEY` | S3 Secret Key | `6fd1bf27-80d8-4f33-ad8a-9ec137cf485v` |
| `AWS_ENDPOINT_URL` | S3-compatible endpoint | `https://storage.c2.liara.space` |
| `S3_BUCKET` | Bucket name | `ako-backup` |
| `AWS_DEFAULT_REGION` | Region (for AWS) | `default` |

---

## 🕐 Cron Schedule

By default, it runs **every 6 hours**:

```
0 */6 * * * root /scripts/backup.sh
```

To change this, edit the Dockerfile or override the cron job in your derived image.

---

## 🔁 Manual Backup

```bash
docker exec -it mongodb-backup /bin/bash /scripts/backup.sh
```

---

## 🧰 Restore Backup

To restore a backup from S3:

```bash
aws --endpoint-url=$AWS_ENDPOINT_URL s3 cp s3://$S3_BUCKET/mongodb-backup-2025-11-01-1200.tar.gz /tmp/
tar -xzf /tmp/mongodb-backup-2025-11-01-1200.tar.gz -C /tmp/
mongorestore --uri="mongodb://user:pass@mongodb:27017/db" /tmp/dump
```

---

## 🧑‍💻 Author

**Erfan Hekmati**  
🌐 [zarrinto.ir](https://zarrinto.ir)  
📦 Docker Hub: [erfanhekmati/mongodb-s3-backup](https://hub.docker.com/r/erfanhekmati/mongodb-s3-backup)

---

## 🪶 License

MIT License
