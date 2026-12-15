import { OAuthService } from './oauth.service';

describe('BE-P6-004 OAuthService and the Apple token', () => {
  const identity = {
    provider: 'apple' as const,
    subject: 'apple-sub',
    email: 'me@privaterelay.appleid.com',
    clientId: 'com.vanhuy.freeva',
  };
  const session = { id: 's', userId: 'u', createdAt: new Date(), expiresAt: new Date(), lastUsedAt: null };

  function make() {
    const repository = {
      hasChallenge: jest.fn().mockResolvedValue(true),
      login: jest.fn().mockResolvedValue({ session, created: true }),
      saveRefreshToken: jest.fn(),
    };
    const verifier = { assertEnabled: jest.fn(), verify: jest.fn().mockResolvedValue(identity) };
    const crypto = {
      token: () => 'a'.repeat(64),
      digest: (value: string) => `h(${value})`,
      encrypt: (value: string) => `enc(${value})`,
      decrypt: (value: string) => {
        if (!value.startsWith('enc(')) throw new Error('bad');
        return value.slice(4, -1);
      },
    };
    const apple = { exchange: jest.fn().mockResolvedValue('refresh-1'), revoke: jest.fn().mockResolvedValue(true) };
    const google = {
      enabled: true,
      clientId: 'web.apps.googleusercontent.com',
      exchange: jest.fn().mockResolvedValue('g-refresh'),
      revoke: jest.fn().mockResolvedValue(true),
    };
    const service = new OAuthService(
      repository as never,
      verifier as never,
      crypto as never,
      apple as never,
      google as never,
    );
    return { service, repository, verifier, apple, google };
  }

  it('keeps the refresh token, encrypted, for the client the token was issued to', async () => {
    const { service, repository, apple } = make();
    await service.login('apple', 'id', 'c'.repeat(64), { authorizationCode: 'code-1' });
    expect(apple.exchange).toHaveBeenCalledWith('com.vanhuy.freeva', 'code-1');
    expect(repository.saveRefreshToken).toHaveBeenCalledWith(identity, 'com.vanhuy.freeva', 'enc(refresh-1)');
  });

  it('signs in even when Apple gives no token or the save fails', async () => {
    const { service, repository, apple } = make();
    apple.exchange.mockResolvedValueOnce(null);
    await expect(service.login('apple', 'id', 'c'.repeat(64), { authorizationCode: 'x' })).resolves.toMatchObject({ sessionId: 's' });
    expect(repository.saveRefreshToken).not.toHaveBeenCalled();
    repository.saveRefreshToken.mockRejectedValueOnce(new Error('db'));
    await expect(service.login('apple', 'id', 'c'.repeat(64), { authorizationCode: 'x' })).resolves.toMatchObject({ sessionId: 's' });
  });

  it('asks nothing of Apple without a code, or when the sign-in failed', async () => {
    const { service, repository, apple } = make();
    await service.login('apple', 'id', 'c'.repeat(64));
    repository.login.mockResolvedValueOnce('emailInUse');
    await expect(service.login('apple', 'id', 'c'.repeat(64), { authorizationCode: 'x' })).rejects.toMatchObject({ status: 409 });
    expect(apple.exchange).not.toHaveBeenCalled();
  });

  it('revokes stored Apple tokens and skips one it cannot read', async () => {
    const { service, apple } = make();
    await service.revokeStored([
      { provider: 'apple', clientId: 'com.vanhuy.freeva', refreshTokenEncrypted: 'garbage' },
      { provider: 'apple', clientId: 'com.vanhuy.freeva', refreshTokenEncrypted: 'enc(refresh-1)' },
    ]);
    expect(apple.revoke).toHaveBeenCalledTimes(1);
    expect(apple.revoke).toHaveBeenCalledWith('com.vanhuy.freeva', 'refresh-1');
    apple.revoke.mockResolvedValueOnce(false);
    await expect(
      service.revokeStored([{ provider: 'apple', clientId: 'c', refreshTokenEncrypted: 'enc(r)' }]),
    ).resolves.toBeUndefined();
  });

  describe('Google', () => {
    const google = { ...identity, provider: 'google' as const, subject: 'g-sub', clientId: 'ios.apps.googleusercontent.com' };

    it('keeps the refresh token under the server client ID', async () => {
      const { service, repository, verifier, google: tokens } = make();
      verifier.verify.mockResolvedValueOnce(google);
      await service.login('google', 'id', 'c'.repeat(64), { authorizationCode: 'code-g' });
      expect(tokens.exchange).toHaveBeenCalledWith('code-g');
      expect(repository.saveRefreshToken).toHaveBeenCalledWith(
        expect.objectContaining({ provider: 'google', subject: 'g-sub' }),
        'web.apps.googleusercontent.com',
        'enc(g-refresh)',
      );
    });

    it('signs in without a code, when disabled, or when the exchange fails', async () => {
      const { service, repository, verifier, google: tokens } = make();
      verifier.verify.mockResolvedValue(google);
      await service.login('google', 'id', 'c'.repeat(64));
      expect(tokens.exchange).not.toHaveBeenCalled();
      tokens.enabled = false;
      await service.login('google', 'id', 'c'.repeat(64), { authorizationCode: 'x' });
      expect(tokens.exchange).not.toHaveBeenCalled();
      tokens.enabled = true;
      tokens.exchange.mockRejectedValueOnce(new Error('down'));
      await expect(
        service.login('google', 'id', 'c'.repeat(64), { authorizationCode: 'x' }),
      ).resolves.toMatchObject({ sessionId: 's' });
      expect(repository.saveRefreshToken).not.toHaveBeenCalled();
    });

    it('revokes stored Google tokens', async () => {
      const { service, google: tokens, apple } = make();
      await service.revokeStored([
        { provider: 'google', clientId: 'web', refreshTokenEncrypted: 'enc(g-refresh)' },
      ]);
      expect(tokens.revoke).toHaveBeenCalledWith('g-refresh');
      expect(apple.revoke).not.toHaveBeenCalled();
    });
  });
});
