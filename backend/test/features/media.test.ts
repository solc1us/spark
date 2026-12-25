import { buildTestApp, expectPending } from '../support/app';

let fixture: Awaited<ReturnType<typeof buildTestApp>>;
beforeAll(async () => {
  fixture = await buildTestApp({ userId: 'u2' });
});
afterAll(async () => {
  await fixture?.app.close();
});

test.each(['GET /photos/:id'])('Phase 1 placeholder: %s', async (operation) => {
  await expectPending(fixture.app, operation);
});
