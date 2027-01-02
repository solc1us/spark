import { Logger } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { ApiError } from '../../src/common/api-error';
import { PhotoStorage } from '../../src/modules/media/storage';
import { parseCreateSessionPayload } from '../../src/modules/parking-create/parking-create-payload';
import {
  ParkingCreateRepository,
  ParkingCreateWorkError,
} from '../../src/modules/parking-create/parking-create.repository';
import { ParkingCreateService } from '../../src/modules/parking-create/parking-create.service';
import { PrismaService } from '../../src/prisma/prisma.service';

const payload = parseCreateSessionPayload(
  JSON.stringify({
    vehicleId: 'v1',
    cityId: 'c1',
    mode: 'free',
    environment: 'outdoor',
    latitude: -6.9,
    longitude: 107.6,
    locationSource: 'manual',
    tariff: { type: 'free' },
  }),
);
const vehicleFile = { buffer: Buffer.from('vehicle'), mimetype: 'image/jpeg' };
const landmarkFile = {
  buffer: Buffer.from('landmark'),
  mimetype: 'image/jpeg',
};
const vehicle = {
  kind: 'vehicle',
  storageKey: 'vehicle-key',
  mimeType: 'image/jpeg',
};
const landmark = {
  kind: 'landmark',
  storageKey: 'landmark-key',
  mimeType: 'image/jpeg',
};
const session = { id: 's1' };
const photos = { save: jest.fn(), remove: jest.fn() };
const repository = { create: jest.fn() };
let service: ParkingCreateService;

beforeAll(async () => {
  const module = await Test.createTestingModule({
    providers: [
      ParkingCreateService,
      { provide: PhotoStorage, useValue: photos },
      { provide: ParkingCreateRepository, useValue: repository },
    ],
  }).compile();
  service = module.get(ParkingCreateService);
});

beforeEach(() => {
  jest.resetAllMocks();
  jest.spyOn(Logger.prototype, 'error').mockImplementation(() => {});
  photos.save.mockImplementation(async (_file: unknown, kind: string) =>
    kind === 'vehicle' ? vehicle : landmark,
  );
  photos.remove.mockResolvedValue(undefined);
  repository.create.mockResolvedValue(session);
});

afterEach(() => jest.restoreAllMocks());

test('stores the photos and passes their references to the repository', async () => {
  await expect(
    service.create('u1', payload, vehicleFile, landmarkFile),
  ).resolves.toBe(session);
  expect(photos.save).toHaveBeenNthCalledWith(1, vehicleFile, 'vehicle');
  expect(photos.save).toHaveBeenNthCalledWith(2, landmarkFile, 'landmark');
  expect(repository.create).toHaveBeenCalledWith(
    'u1',
    payload,
    vehicle,
    landmark,
  );
  expect(photos.remove).not.toHaveBeenCalled();
});

test('supports a session without a landmark photo', async () => {
  await service.create('u1', payload, vehicleFile);
  expect(photos.save).toHaveBeenCalledTimes(1);
  expect(repository.create).toHaveBeenCalledWith(
    'u1',
    payload,
    vehicle,
    undefined,
  );
});

test('does not create a session when the vehicle photo fails', async () => {
  const failure = new Error('Foto gagal disimpan.');
  photos.save.mockRejectedValueOnce(failure);
  await expect(service.create('u1', payload, vehicleFile)).rejects.toBe(
    failure,
  );
  expect(photos.remove).not.toHaveBeenCalled();
  expect(repository.create).not.toHaveBeenCalled();
});

test('cleans the first photo if saving the landmark fails', async () => {
  const failure = new Error('Foto gagal disimpan.');
  photos.save.mockResolvedValueOnce(vehicle).mockRejectedValueOnce(failure);
  await expect(
    service.create('u1', payload, vehicleFile, landmarkFile),
  ).rejects.toBe(failure);
  expect(photos.remove).toHaveBeenCalledWith('vehicle-key');
  expect(repository.create).not.toHaveBeenCalled();
});

test('cleans saved photos and preserves a rejected transaction error', async () => {
  const failure = new ApiError(409, 'CONFLICT', 'Sesi sudah aktif.');
  repository.create.mockRejectedValueOnce(new ParkingCreateWorkError(failure));
  await expect(
    service.create('u1', payload, vehicleFile, landmarkFile),
  ).rejects.toBe(failure);
  expect(photos.remove).toHaveBeenCalledTimes(2);
  expect(photos.remove).toHaveBeenCalledWith('vehicle-key');
  expect(photos.remove).toHaveBeenCalledWith('landmark-key');
});

test('cleans files when the real repository rejects a vehicle', async () => {
  const tx = { $queryRaw: jest.fn().mockResolvedValue([]) };
  const prisma = {
    $transaction: jest.fn(
      async (operation: (transaction: typeof tx) => Promise<unknown>) =>
        operation(tx),
    ),
  };
  const module = await Test.createTestingModule({
    providers: [
      ParkingCreateService,
      ParkingCreateRepository,
      { provide: PrismaService, useValue: prisma },
      { provide: PhotoStorage, useValue: photos },
    ],
  }).compile();
  try {
    await expect(
      module
        .get(ParkingCreateService)
        .create('u1', payload, vehicleFile, landmarkFile),
    ).rejects.toMatchObject({ status: 404, code: 'NOT_FOUND' });
    expect(photos.remove).toHaveBeenCalledWith('vehicle-key');
    expect(photos.remove).toHaveBeenCalledWith('landmark-key');
  } finally {
    await module.close();
  }
});

test('reports cleanup failures and still attempts to remove both files', async () => {
  repository.create.mockRejectedValueOnce(
    new ParkingCreateWorkError(new Error('Database gagal.')),
  );
  photos.remove.mockRejectedValueOnce(new Error('Hapus gagal.'));
  await expect(
    service.create('u1', payload, vehicleFile, landmarkFile),
  ).rejects.toBeInstanceOf(AggregateError);
  expect(photos.remove).toHaveBeenCalledTimes(2);
  expect(Logger.prototype.error).toHaveBeenCalledWith(
    expect.stringContaining('Hapus gagal.'),
    expect.any(String),
  );
});

test('preserves files when the transaction outcome is unknown', async () => {
  repository.create.mockRejectedValueOnce(new Error('Koneksi terputus.'));
  await expect(
    service.create('u1', payload, vehicleFile, landmarkFile),
  ).rejects.toMatchObject({ status: 503, code: 'SAVE_UNCERTAIN' });
  expect(photos.remove).not.toHaveBeenCalled();
  expect(Logger.prototype.error).toHaveBeenCalled();
});
