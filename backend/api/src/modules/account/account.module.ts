import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { MailModule } from '../mail/mail.module';
import { AccountDeletionController } from './account-deletion.controller';
import { AccountController } from './account.controller';
import { AccountService } from './account.service';
import { ACCOUNT_REPOSITORY } from './domain/account.repository';
import { PausedAccountWorker } from './infrastructure/paused-account.worker';
import { PausedAccountService } from './paused-account.service';
import { PrismaAccountRepository } from './infrastructure/prisma-account.repository';

@Module({
  imports: [AuthModule, MailModule],
  controllers: [AccountController, AccountDeletionController],
  providers: [AccountService, PausedAccountService, PausedAccountWorker, { provide: ACCOUNT_REPOSITORY, useClass: PrismaAccountRepository }],
})
export class AccountModule {}
