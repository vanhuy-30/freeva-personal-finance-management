-- BE-P2-102: single-use email token for deleting an account from the web.
ALTER TYPE "AuthTokenPurpose" ADD VALUE IF NOT EXISTS 'delete_account';
