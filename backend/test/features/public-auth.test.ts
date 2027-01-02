import bcrypt from 'bcryptjs';
import request from 'supertest';
import { Prisma } from '@prisma/client';

import { PrismaService } from '../../src/prisma/prisma.service';
import { buildTestApp } from '../support/app';

let fixture: Awaited<ReturnType<typeof buildTestApp>>;

const password = 'password-test-123';

const user = {
  id: 'u1',
  name: 'Petra',
  email: 'petra@example.test'
};

const create = jest.fn();
const findUnique = jest.fn();
const previousSecret = process.env.JWT_SECRET;

beforeAll(async () => {
  process.env.JWT_SECRET =
    'unit-test-only-secret-at-least-32-characters';

  create.mockResolvedValue(user);

  findUnique.mockResolvedValue({
    ...user,
    passwordHash: await bcrypt.hash(password, 4)
  });

  fixture = await buildTestApp({
    override: b =>
      b.overrideProvider(PrismaService).useValue({
        user: { create, findUnique }
      })
  });
});

afterAll(async () => {
  await fixture?.app.close();

  if (previousSecret === undefined) {
    delete process.env.JWT_SECRET;
  } else {
    process.env.JWT_SECRET = previousSecret;
  }
});

const server = () =>
  request(fixture.app.getHttpServer());

test('register normalizes email, hashes password and returns no hash', async () => {
  const res = await server()
    .post('/api/auth/register')
    .send({
      name: ' Petra ',
      email: ' PETRA@EXAMPLE.TEST ',
      password
    })
    .expect(201);

  expect(res.body.data.user).toEqual(user);
  expect(typeof res.body.data.token).toBe('string');

  const data = create.mock.calls.at(-1)![0].data;

  expect(data.email).toBe(user.email);
  expect(data.name).toBe(user.name);
  expect(data.passwordHash).not.toBe(password);

  expect(
    await bcrypt.compare(password, data.passwordHash)
  ).toBe(true);

  expect(res.text).not.toContain('passwordHash');
});

test('login returns JWT and profile; wrong password returns 401', async () => {
  const res = await server()
    .post('/api/auth/login')
    .send({
      email: user.email,
      password
    })
    .expect(200);

  expect(res.body.data.user).toEqual(user);
  expect(typeof res.body.data.token).toBe('string');

  await server()
    .post('/api/auth/login')
    .send({
      email: user.email,
      password: 'wrong'
    })
    .expect(401);
});

test('invalid registration returns 422; duplicate email returns 409', async () => {
  await server()
    .post('/api/auth/register')
    .send({
      name: '',
      email: 'invalid',
      password: 'a'
    })
    .expect(422);

  create.mockRejectedValueOnce(
    new Prisma.PrismaClientKnownRequestError(
      'duplicate',
      {
        code: 'P2002',
        clientVersion: 'test'
      }
    )
  );

  await server()
    .post('/api/auth/register')
    .send({
      name: user.name,
      email: user.email,
      password
    })
    .expect(409);
});