import { ConfigService } from '@nestjs/config';
import { S3Disk, StorageModule } from '@nestjs/storage';

/**
 * The private bucket (ADR-08): inject `StorageDisk`. Files go in and out through pre-signed
 * URLs only. Development uses MinIO from docker-compose.yml; any S3-compatible store works
 * by changing the S3_* settings (NFR-10).
 */
export const PrivateStorageModule = StorageModule.forRootAsync({
  inject: [ConfigService],
  useFactory: (config: ConfigService) => ({
    disks: {
      private: new S3Disk({
        bucket: config.getOrThrow<string>('S3_BUCKET'),
        region: config.getOrThrow<string>('S3_REGION'),
        endpoint: config.get<string>('S3_ENDPOINT') || undefined,
        forcePathStyle: config.get<string>('S3_FORCE_PATH_STYLE') === 'true',
        credentials: {
          accessKeyId: config.getOrThrow<string>('S3_ACCESS_KEY_ID'),
          secretAccessKey: config.getOrThrow<string>('S3_SECRET_ACCESS_KEY'),
        },
        // Encryption at rest (NFR-06). Empty for local MinIO, which runs without a key service.
        serverSideEncryption: (config.get<string>('S3_SERVER_SIDE_ENCRYPTION') || undefined) as 'AES256' | undefined,
      }),
    },
  }),
});
