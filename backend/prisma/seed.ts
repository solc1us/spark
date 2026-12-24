import 'dotenv/config';
import bcrypt from 'bcryptjs';
import { mkdir, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { ConfigService } from '@nestjs/config';
import { PrismaService } from '../src/prisma/prisma.service';

async function seed(): Promise<void> {
  const config = new ConfigService();
  const url = new URL(config.getOrThrow<string>('DATABASE_URL'));
  if (!['localhost', '127.0.0.1', '[::1]'].includes(url.hostname)) {
    throw new Error('Seed demo hanya untuk PostgreSQL lokal.');
  }
  const password = process.env.SEED_PASSWORD;
  if (!password || password.length < 10)
    throw new Error('Isi SEED_PASSWORD lokal minimal 10 karakter.');
  const passwordHash = await bcrypt.hash(password, 10);
  const db = new PrismaService(config);
  const uploads = process.env.UPLOAD_DIR || 'uploads';
  const photos = ['vehicle', 'landmark', 'vehicle'];
  // Small test PNG files, not actual user photos.
  const png = Buffer.from(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
    'base64',
  );
  try {
    await mkdir(uploads, { recursive: true });
    for (const i of photos.keys()) {
      await writeFile(join(uploads, `fixture-${i + 1}.png`), png, {
        flag: 'wx',
      }).catch((error: NodeJS.ErrnoException) => {
        if (error.code !== 'EEXIST') throw error;
      });
    }
    await db.$transaction(async (tx) => {
      // Re-running the seed preserves any existing rows, including changed passwords.
      await tx.user.upsert({
        where: { id: 'u1' },
        create: {
          id: 'u1',
          name: 'Pengguna Demo',
          email: 'demo@example.test',
          passwordHash,
        },
        update: {},
      });
      await tx.user.upsert({
        where: { id: 'u2' },
        create: {
          id: 'u2',
          name: 'Akun Kosong',
          email: 'empty@example.test',
          passwordHash,
        },
        update: {},
      });
      await tx.vehicle.upsert({
        where: { id: 'v1' },
        create: {
          id: 'v1',
          userId: 'u1',
          name: 'Brio',
          type: 'car',
          plate: 'D 1234 ABC',
          color: 'Putih',
          isPrimary: true,
        },
        update: {},
      });
      await tx.vehicle.upsert({
        where: { id: 'v2' },
        create: {
          id: 'v2',
          userId: 'u1',
          name: 'Vario',
          type: 'motorcycle',
          plate: 'D 5678 XYZ',
          color: 'Hitam',
        },
        update: {},
      });
      await tx.city.upsert({
        where: { id: 'c1' },
        create: {
          id: 'c1',
          name: 'Bandung',
          latitude: -6.917,
          longitude: 107.61,
        },
        update: {},
      });
      await tx.city.upsert({
        where: { id: 'c2' },
        create: {
          id: 'c2',
          name: 'Jakarta',
          latitude: -6.1754,
          longitude: 106.8272,
        },
        update: {},
      });
      await tx.parkingPlace.upsert({
        where: { id: 'm1' },
        create: {
          id: 'm1',
          name: 'Mall Contoh',
          cityId: 'c1',
          latitude: -6.9147,
          longitude: 107.6098,
        },
        update: {},
      });
      await tx.parkingPlace.upsert({
        where: { id: 'm2' },
        create: {
          id: 'm2',
          name: 'Mall Contoh Jakarta',
          cityId: 'c2',
          latitude: -6.19,
          longitude: 106.82,
        },
        update: {},
      });
      await tx.parkingSession.upsert({
        where: { id: 's1' },
        create: {
          id: 's1',
          userId: 'u1',
          vehicleId: 'v1',
          cityId: 'c1',
          placeId: 'm1',
          mode: 'structured',
          category: 'mall',
          environment: 'indoor',
          floor: 'B2',
          zone: 'C',
          pillar: '12',
          notes: 'Dekat lift utama',
          latitude: -6.914744,
          longitude: 107.60981,
          locationSource: 'manual',
          tariffType: 'hourly',
          firstHour: 5000,
          nextHour: 4000,
          maxPerSession: 30000,
        },
        update: {},
      });
      await tx.parkingSession.upsert({
        where: { id: 's2' },
        create: {
          id: 's2',
          userId: 'u1',
          vehicleId: 'v2',
          cityId: 'c2',
          mode: 'free',
          placeName: 'Taman Contoh',
          environment: 'outdoor',
          latitude: -6.1754,
          longitude: 106.8272,
          locationSource: 'gps',
          tariffType: 'flat',
          flatFee: 5000,
          finalEstimatedCost: 5000,
          status: 'completed',
          startedAt: new Date('2026-12-20T03:00:00Z'),
          completedAt: new Date('2026-12-20T04:30:00Z'),
        },
        update: {},
      });
      for (const [i, kind] of photos.entries()) {
        await tx.parkingPhoto.upsert({
          where: { id: `p${i + 1}` },
          create: {
            id: `p${i + 1}`,
            sessionId: i === 2 ? 's2' : 's1',
            kind,
            storageKey: `fixture-${i + 1}.png`,
            mimeType: 'image/png',
          },
          update: {},
        });
      }
    });
    console.log('Data uji Spark tersedia.');
  } finally {
    await db.$disconnect();
  }
}

void seed().catch(() => {
  console.error('Seed Spark gagal. Periksa konfigurasi dan data pengembangan.');
  process.exitCode = 1;
});
