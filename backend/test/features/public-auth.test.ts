import { buildTestApp, expectPending } from '../support/app';

let fixture: Awaited<ReturnType<typeof buildTestApp>>;
beforeAll(async () => {
  fixture = await buildTestApp();
});
afterAll(async () => {
  await fixture?.app.close();
});

test.each(['POST /auth/register', 'POST /auth/login'])(
  'Phase 1 placeholder: %s',
  async (operation) => {
    await expectPending(fixture.app, operation);
  },
);
