import { exportPKCS8, generateKeyPair, jwtVerify, type KeyLike } from 'jose';
import { AppleTokens } from './apple-tokens';

describe('BE-P6-004 AppleTokens', () => {
  let publicKey: KeyLike;
  let env: Record<string, string>;

  beforeAll(async () => {
    const pair = await generateKeyPair('ES256', { extractable: true });
    publicKey = pair.publicKey;
    env = {
      APPLE_SIGN_IN_TEAM_ID: 'TEAM123456',
      APPLE_SIGN_IN_KEY_ID: 'KEY1234567',
      APPLE_SIGN_IN_PRIVATE_KEY_BASE64: Buffer.from(
        await exportPKCS8(pair.privateKey),
      ).toString('base64'),
    };
  });

  const make = (values: Record<string, string>) => {
    const tokens = new AppleTokens({ get: (key: string) => values[key] } as never);
    const send = jest.fn();
    tokens.send = send;
    return { tokens, send };
  };
  const answer = (status: number, body = '') =>
    ({ ok: status < 300, status, text: async () => body }) as Response;
  const form = (send: jest.Mock) =>
    new URLSearchParams((send.mock.calls[0][1] as RequestInit).body as string);

  it('does nothing without the key', async () => {
    const { tokens, send } = make({ APPLE_SIGN_IN_TEAM_ID: 'T' });
    expect(tokens.enabled).toBe(false);
    await expect(tokens.exchange('com.vanhuy.freeva', 'code')).resolves.toBeNull();
    await expect(tokens.revoke('com.vanhuy.freeva', 'r')).resolves.toBe(false);
    expect(send).not.toHaveBeenCalled();
  });

  it('trades the code with a client secret signed by the key', async () => {
    const { tokens, send } = make(env);
    send.mockResolvedValue(
      answer(200, JSON.stringify({ refresh_token: 'refresh-1', id_token: 'x' })),
    );
    await expect(tokens.exchange('com.vanhuy.freeva', 'code-1')).resolves.toBe('refresh-1');
    expect(send.mock.calls[0][0]).toBe('https://appleid.apple.com/auth/token');
    const body = form(send);
    expect(body.get('client_id')).toBe('com.vanhuy.freeva');
    expect(body.get('code')).toBe('code-1');
    expect(body.get('grant_type')).toBe('authorization_code');
    const { payload, protectedHeader } = await jwtVerify(
      body.get('client_secret')!,
      publicKey,
      { issuer: 'TEAM123456', audience: 'https://appleid.apple.com', subject: 'com.vanhuy.freeva' },
    );
    expect(protectedHeader).toMatchObject({ alg: 'ES256', kid: 'KEY1234567' });
    expect(payload.exp! - payload.iat!).toBeLessThanOrEqual(300);
  });

  it('revokes the refresh token', async () => {
    const { tokens, send } = make(env);
    send.mockResolvedValue(answer(200));
    await expect(tokens.revoke('com.vanhuy.freeva', 'refresh-1')).resolves.toBe(true);
    expect(send.mock.calls[0][0]).toBe('https://appleid.apple.com/auth/revoke');
    const body = form(send);
    expect(body.get('token')).toBe('refresh-1');
    expect(body.get('token_type_hint')).toBe('refresh_token');
  });

  it('treats a refusal, a bad answer or a network error as no result', async () => {
    const { tokens, send } = make(env);
    send.mockResolvedValueOnce(answer(400, '{"error":"invalid_grant"}'));
    await expect(tokens.exchange('c', 'code')).resolves.toBeNull();
    send.mockResolvedValueOnce(answer(200, '{}'));
    await expect(tokens.exchange('c', 'code')).resolves.toBeNull();
    send.mockRejectedValueOnce(new Error('offline'));
    await expect(tokens.revoke('c', 'r')).resolves.toBe(false);
    send.mockResolvedValueOnce(answer(500));
    await expect(tokens.revoke('c', 'r')).resolves.toBe(false);
  });

  it('a broken key loses the call, not the request', async () => {
    const { tokens, send } = make({
      ...env,
      APPLE_SIGN_IN_PRIVATE_KEY_BASE64: Buffer.from('not a key').toString('base64'),
    });
    await expect(tokens.exchange('c', 'code')).resolves.toBeNull();
    expect(send).not.toHaveBeenCalled();
  });
});
