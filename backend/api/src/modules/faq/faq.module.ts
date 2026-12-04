import { Module } from '@nestjs/common';
import { StaffAuthGuard } from '../staff-auth/staff-auth.guard';
import { AdminFaqController, PublicFaqController } from './faq.controller';
import { FaqRepository } from './faq.repository';

@Module({
  controllers: [PublicFaqController, AdminFaqController],
  providers: [StaffAuthGuard, FaqRepository],
})
export class FaqModule {}
