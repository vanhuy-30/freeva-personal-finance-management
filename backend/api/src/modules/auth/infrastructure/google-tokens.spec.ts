import { GoogleTokens } from './google-tokens';

describe('GoogleTokens', () => {
  const env = {
    GOOGLE_OAUTH_SERVER_CLIENT_ID: 'web.apps.googleusercontent.com',
    GOOGLE_OAUTH_CLIENT_SECRET: 'secret-1',
  };
  const make = (values: Record<string, string>) => {
    const tokens = new GoogleTokens({ get: (key: string) => values[key] } as never);
    const send = jest.fn();
    tokens.send = send;
    return { tokens, send };
  };
  const answer = (status: number, body = '') =>
    ({ ok: status < 300, status, text: async () => body }) as Response;
  const form = (send: jest.Mock) =>
    new URLSearchParams((send.mock.calls[0][1] as RequestInit).body as string);

  it('does nothing without the client ID and secret', async () => {
    const { tokens, send } = make({ GOOGLE_OAUTH_SERVER_CLIENT_ID: 'web' });
    expect(tokens.enabled).toBe(false);
    await expect(tokens.exchange('code')).resolves.toBeNull();
    await expect(tokens.revoke('r')).resolves.toBe(false);
    expect(send).not.toHaveBeenCalled();
  });

  it('trades the code for a refresh token', async () => {
    const { tokens, send } = make(env);
    send.mockResolvedValue(answer(200, JSON.stringify({ refresh_token: 'refresh-1', access_token: 'x' })));
    await expect(tokens.exchange('code-1')).resolves.toBe('refresh-1');
    expect(send.mock.calls[0][0]).toBe('https://oauth2.googleapis.com/token');
    const body = form(send);
    expect(body.get('client_id')).toBe('web.apps.googleusercontent.com');
    expect(body.get('client_secret')).toBe('secret-1');
    expect(body.get('code')).toBe('code-1');
    expect(body.get('grant_type')).toBe('authorization_code');
  });

  it('gives null when Google sends no refresh token, refuses, or is unreachable', async () => {
    const { tokens, send } = make(env);
    send.mockResolvedValueOnce(answer(200, JSON.stringify({ access_token: 'x' })));
    await expect(tokens.exchange('c')).resolves.toBeNull();
    send.mockResolvedValueOnce(answer(400, '{"error":"invalid_grant"}'));
    await expect(tokens.exchange('c')).resolves.toBeNull();
    send.mockRejectedValueOnce(new Error('down'));
    await expect(tokens.exchange('c')).resolves.toBeNull();
  });

  it('revokes the refresh token', async () => {
    const { tokens, send } = make(env);
    send.mockResolvedValue(answer(200));
    await expect(tokens.revoke('refresh-1')).resolves.toBe(true);
    expect(send.mock.calls[0][0]).toBe('https://oauth2.googleapis.com/revoke');
    expect(form(send).get('token')).toBe('refresh-1');
    send.mockResolvedValueOnce(answer(400));
    await expect(tokens.revoke('r')).resolves.toBe(false);
  });
});
