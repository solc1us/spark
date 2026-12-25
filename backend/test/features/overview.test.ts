import { buildTestApp, expectPending } from '../support/app';

let fixture: Awaited<ReturnType<typeof buildTestApp>>;
beforeAll(async () => {
  fixture = await buildTestApp({ userId: 'u1' });
});
afterAll(async () => {
  await fixture?.app.close();
});

test.each(['GET /sessions', 'GET /statistics'])(
  'Phase 1 placeholder: %s',
  async (operation) => {
    await expectPending(fixture.app, operation);
  },
);
