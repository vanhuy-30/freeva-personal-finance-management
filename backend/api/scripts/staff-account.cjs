// BE-P7-E03: set the one web admin account (email + password).
//   pnpm --filter @freeva/api staff:account -- --email you@example.com
// No account yet → creates it. One already → changes its email and password and signs it out
// everywhere. The password is typed twice without echo; it is never printed, logged or put in argv.
require('reflect-metadata');
const readline = require('node:readline');
const argon2 = require('argon2');
const { ConfigModule } = require('@nestjs/config');
const { PrismaClient } = require('@prisma/client');

const MIN_LENGTH = 12;
const LETTER_AND_DIGIT = /^(?=[\s\S]*\p{L})(?=[\s\S]*\p{Nd})[\s\S]*$/u;

function readEmail(argv) {
  const at = argv.indexOf('--email');
  const email = at >= 0 ? (argv[at + 1] ?? '').trim().toLowerCase() : '';
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || email.length > 254) {
    throw new UsageError('Usage: pnpm --filter @freeva/api staff:account -- --email you@example.com');
  }
  return email;
}

/** Reads lines in order (buffered, so piped input works); on a terminal nothing typed is echoed. */
function prompter() {
  const tty = Boolean(process.stdin.isTTY);
  const rl = readline.createInterface({ input: process.stdin, output: process.stdout, terminal: tty });
  if (tty) rl._writeToOutput = () => {};
  const lines = rl[Symbol.asyncIterator]();
  return {
    async ask(question) {
      process.stdout.write(question);
      const { value } = await lines.next();
      process.stdout.write('\n');
      return value ?? '';
    },
    close: () => rl.close(),
  };
}

class UsageError extends Error {}

async function main() {
  await ConfigModule.forRoot({ envFilePath: ['.env', '../../.env'] });
  const email = readEmail(process.argv.slice(2));
  const input = prompter();
  const password = await input.ask('Mật khẩu (ít nhất 12 ký tự, có chữ và số): ');
  const again = await input.ask('Nhập lại mật khẩu: ');
  input.close();
  if (password.length < MIN_LENGTH || password.length > 128 || !LETTER_AND_DIGIT.test(password)) {
    throw new UsageError('Mật khẩu cần 12–128 ký tự, có cả chữ và số.');
  }
  if (again !== password) throw new UsageError('Hai lần nhập không khớp.');

  // Same argon2id settings as app passwords (AuthCrypto).
  const passwordHash = await argon2.hash(password, { type: argon2.argon2id, memoryCost: 19456, timeCost: 2, parallelism: 1 });
  const prisma = new PrismaClient();
  try {
    const result = await prisma.$transaction(async (tx) => {
      const accounts = await tx.staffAccount.findMany({ select: { id: true } });
      if (accounts.length > 1) throw new UsageError('Có nhiều hơn một tài khoản quản trị; kiểm tra bảng StaffAccount.');
      const existing = accounts[0];
      if (!existing) {
        const created = await tx.staffAccount.create({ data: { email, passwordHash } });
        await tx.auditEvent.create({ data: { actorType: 'system', action: 'staff.account_create', targetType: 'staff', targetId: created.id, outcome: 'success' } });
        return 'created';
      }
      await tx.staffAccount.update({ where: { id: existing.id }, data: { email, passwordHash } });
      await tx.staffSession.deleteMany({ where: { staffId: existing.id } });
      await tx.auditEvent.create({ data: { actorType: 'system', action: 'staff.account_reset', targetType: 'staff', targetId: existing.id, outcome: 'success' } });
      return 'updated';
    });
    console.log(result === 'created'
      ? 'Đã tạo tài khoản quản trị.'
      : 'Đã đổi email và mật khẩu tài khoản quản trị; mọi phiên cũ đã bị đăng xuất.');
  } finally {
    await prisma.$disconnect();
  }
}

main().catch((error) => {
  // Never dump database errors: they can carry the connection string.
  console.error(error instanceof UsageError ? error.message : 'Không lưu được tài khoản. Kiểm tra DATABASE_URL và migration.');
  process.exitCode = 1;
});
