import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { ConsentController } from './consent.controller';
import { ConsentService } from './consent.service';
import { CONSENT_REPOSITORY } from './domain/consent';
import { PrismaConsentRepository } from './infrastructure/prisma-consent.repository';

@Module({
  imports: [AuthModule],
  controllers: [ConsentController],
  providers: [ConsentService, { provide: CONSENT_REPOSITORY, useClass: PrismaConsentRepository }],
})
export class ConsentModule {}
